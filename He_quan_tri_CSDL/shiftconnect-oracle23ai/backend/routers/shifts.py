from datetime import datetime
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel
import oracledb
from db import get_db, rows_to_dicts, extract_ora_error_message
from ai_vector import generate_embedding

router = APIRouter(prefix="/api", tags=["Job Shifts & Escrow"])

# =============================================================================
# PYDANTIC SCHEMAS
# =============================================================================

class CreateShiftRequest(BaseModel):
    client_id: int
    title: str
    category: str
    start_time: datetime
    end_time: datetime
    slots: int = 1
    hourly_rate: float
    description_text: Optional[str] = None

class ApplyShiftRequest(BaseModel):
    worker_id: int
    shift_id: int
    notes: Optional[str] = "Ứng tuyển ca làm việc qua ứng dụng ShiftConnect"

# =============================================================================
# ENDPOINTS (DÙNG DEF THƯỜNG ĐỂ KHÔNG BLOCK EVENT LOOP)
# =============================================================================

@router.get("/shifts")
def get_all_shifts(
    status_filter: Optional[str] = None,
    category: Optional[str] = None,
    conn=Depends(get_db)
):
    """
    Lấy danh sách các ca làm việc từ View V_JOB_SHIFTS.
    CHỌN TƯỜNG MINH CÁC CỘT (loại trừ BLOB và VECTOR để tránh lỗi serialize JSON).
    """
    cursor = conn.cursor()
    try:
        query = """
            SELECT 
                SHIFT_ID, CLIENT_ID, COMPANY_NAME, ADDRESS,
                TITLE, CATEGORY, START_TIME, END_TIME,
                DURATION_HOURS, SLOTS_REQUIRED, HOURLY_RATE,
                TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT,
                CREATED_AT
            FROM V_JOB_SHIFTS
            WHERE 1=1
        """
        params = {}
        if status_filter:
            query += " AND STATUS = :st"
            params["st"] = status_filter.upper()
        if category:
            query += " AND CATEGORY = :cat"
            params["cat"] = category

        query += " ORDER BY SHIFT_ID DESC"
        cursor.execute(query, params)
        return rows_to_dicts(cursor)
    finally:
        cursor.close()

@router.post("/shifts")
def create_shift_and_lock_escrow(req: CreateShiftRequest, conn=Depends(get_db)):
    """
    Đăng ca làm việc mới và tự động khóa tiền ký quỹ Escrow:
    1. BẮT BUỘC: Gọi trực tiếp Stored Procedure PKG_SHIFT_OPERATIONS.POST_SHIFT_AND_LOCK_ESCROW
       (Thủ tục tự động trừ số dư ví chủ quán và tạo bản ghi ký quỹ LOCK_ESCROW).
    2. Strip timezone (replace(tzinfo=None)) cho start_time / end_time trước khi bind Oracle.
    3. Sinh vector AI embedding 384 chiều từ description_text và cập nhật đè vào DESC_VECTOR.
    4. Gọi conn.commit() để lưu trữ giao dịch.
    """
    cursor = conn.cursor()
    try:
        # Strip timezone để chuyển sang dạng naive datetime mà Oracle DATE chấp nhận
        st_naive = req.start_time.replace(tzinfo=None)
        et_naive = req.end_time.replace(tzinfo=None)

        # Chuẩn bị biến OUT parameter để nhận SHIFT_ID vừa sinh
        o_shift_id = cursor.var(oracledb.NUMBER)

        # 1. Gọi Package Stored Procedure dùng keyword_parameters để Oracle tự áp dụng DEFAULT NULL
        # cho các tham số VECTOR/BLOB (tránh lỗi ORA-06550 / PLS-00306 khi Python None bị bind thành VARCHAR2)
        cursor.callproc(
            "PKG_SHIFT_OPERATIONS.POST_SHIFT_AND_LOCK_ESCROW",
            keyword_parameters={
                "p_client_id": req.client_id,
                "p_title": req.title,
                "p_category": req.category,
                "p_start_time": st_naive,
                "p_end_time": et_naive,
                "p_slots": req.slots,
                "p_hourly_rate": req.hourly_rate,
                "p_desc_text": req.description_text,
                "o_shift_id": o_shift_id,
            }
        )

        shift_id = int(o_shift_id.getvalue())

        # 2. Sinh vector AI 384 chiều từ description_text và cập nhật vào cột DESC_VECTOR
        if req.description_text and req.description_text.strip():
            real_vec = generate_embedding(req.description_text)
            cursor.execute(
                "UPDATE JOB_SHIFTS SET DESC_VECTOR = :vec WHERE SHIFT_ID = :shift_id",
                {"vec": real_vec, "shift_id": shift_id}
            )

        # 3. Commit giao dịch khóa Escrow và tạo ca
        conn.commit()

        return {
            "success": True,
            "message": f"Đăng ca #{shift_id} thành công! Hệ thống đã tự động khóa tiền Escrow.",
            "shift_id": shift_id
        }
    except oracledb.DatabaseError as e:
        conn.rollback()
        msg = extract_ora_error_message(e)
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=msg)
    finally:
        cursor.close()

@router.get("/shifts/semantic-search")
def search_shifts_semantic(
    q: str = Query(..., description="Nội dung tìm kiếm bằng tiếng Việt tự nhiên"),
    conn=Depends(get_db)
):
    """
    Tìm kiếm ca làm việc thông minh bằng Oracle 23ai AI Vector Search:
    - Chuyển câu hỏi/truy vấn của ứng viên thành vector 384 chiều (Sentence-Transformers).
    - Tính khoảng cách tương đồng Cosine bằng hàm VECTOR_DISTANCE(DESC_VECTOR, :q_vec, COSINE).
    - Trả về danh sách ca kèm điểm tương đồng phần trăm (similarity_score %).
    """
    cursor = conn.cursor()
    try:
        # Sinh vector embedding 384 chiều từ query text
        q_vec = generate_embedding(q)

        # Thực thi truy vấn khoảng cách Cosine trên Oracle 23ai
        sql = """
            SELECT 
                s.SHIFT_ID,
                s.CLIENT_ID,
                c.COMPANY_NAME,
                c.ADDRESS,
                s.TITLE,
                s.CATEGORY,
                s.START_TIME,
                s.END_TIME,
                s.HOURLY_RATE,
                s.SLOTS_REQUIRED,
                s.TOTAL_ESCROW_AMOUNT,
                s.STATUS,
                s.DESCRIPTION_TEXT,
                ROUND(VECTOR_DISTANCE(s.DESC_VECTOR, :q_vec, COSINE), 4) AS DISTANCE_COSINE,
                ROUND((1 - VECTOR_DISTANCE(s.DESC_VECTOR, :q_vec, COSINE)) * 100, 2) AS SIMILARITY_SCORE
            FROM JOB_SHIFTS s
            JOIN BUSINESS_CLIENTS c ON s.CLIENT_ID = c.CLIENT_ID
            WHERE s.STATUS = 'OPEN' 
              AND s.DESC_VECTOR IS NOT NULL
            ORDER BY DISTANCE_COSINE ASC
            FETCH FIRST 10 ROWS ONLY
        """
        cursor.execute(sql, {"q_vec": q_vec})
        return rows_to_dicts(cursor)
    except oracledb.DatabaseError as e:
        msg = extract_ora_error_message(e)
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=msg)
    finally:
        cursor.close()

@router.post("/shifts/apply")
def apply_shift_via_view(req: ApplyShiftRequest, conn=Depends(get_db)):
    """
    Sinh viên nhận ca làm việc:
    BẮT BUỘC: Thực hiện INSERT trực tiếp vào View V_SHIFT_BOOKING!
    - Kích hoạt INSTEAD OF INSERT TRIGGER (TRG_IOI_SHIFT_BOOKING) -> gọi PKG_SHIFT_OPERATIONS.APPLY_SHIFT
    - Kích hoạt COMPOUND TRIGGER (TRG_SHIFT_APP_OVERLAP_CHECK) -> kiểm tra chống nhận 2 ca trùng giờ.
    - Nếu trùng ca, Trigger ném ORA-20001 -> Backend bắt ngoại lệ và trả HTTP 400 kèm câu báo lỗi tiếng Việt.
    """
    cursor = conn.cursor()
    try:
        cursor.execute(
            """
            INSERT INTO V_SHIFT_BOOKING (WORKER_ID, SHIFT_ID, NOTES)
            VALUES (:worker_id, :shift_id, :notes)
            """,
            {
                "worker_id": req.worker_id,
                "shift_id": req.shift_id,
                "notes": req.notes
            }
        )
        conn.commit()

        return {
            "success": True,
            "message": f"Sinh viên #{req.worker_id} đã nhận ca #{req.shift_id} thành công!",
            "worker_id": req.worker_id,
            "shift_id": req.shift_id
        }
    except oracledb.DatabaseError as e:
        conn.rollback()
        msg = extract_ora_error_message(e)
        # Trả về HTTP 400 để Frontend hiển thị toast cảnh báo chặn trùng ca
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=msg)
    finally:
        cursor.close()

@router.get("/shifts/bookings")
def get_shift_bookings(conn=Depends(get_db)):
    """
    Lấy danh sách các đơn nhận ca từ View V_SHIFT_BOOKING (phục vụ Frontend hiển thị lịch/đơn ca).
    Sắp xếp theo đơn mới nhất.
    """
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT 
                APPLICATION_ID, WORKER_ID, WORKER_NAME, WORKER_PHONE,
                SHIFT_ID, SHIFT_TITLE, CATEGORY, START_TIME, END_TIME,
                HOURLY_RATE, CLIENT_ID, CLIENT_NAME, WORK_LOCATION,
                APPLICATION_STATUS, APPLIED_AT, NOTES
            FROM V_SHIFT_BOOKING
            ORDER BY APPLICATION_ID DESC
        """)
        return rows_to_dicts(cursor)
    finally:
        cursor.close()

@router.get("/escrow")
def get_escrow_transactions(conn=Depends(get_db)):
    """
    Lấy danh sách nhật ký ký quỹ và biến động số dư từ View V_ESCROW_TRANSACTIONS.
    Sắp xếp giao dịch mới nhất lên đầu.
    """
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT 
                TXN_ID, SHIFT_ID, SHIFT_TITLE, CLIENT_ID, COMPANY_NAME,
                WORKER_ID, WORKER_NAME, TARGET_TYPE, TXN_TYPE, AMOUNT,
                BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION, CREATED_AT
            FROM V_ESCROW_TRANSACTIONS
            ORDER BY TXN_ID DESC
        """)
        return rows_to_dicts(cursor)
    finally:
        cursor.close()
