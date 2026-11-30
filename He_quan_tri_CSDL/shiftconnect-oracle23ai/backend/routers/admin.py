from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
import oracledb
from db import get_db, rows_to_dicts, extract_ora_error_message

router = APIRouter(prefix="/api/admin", tags=["Admin & KYC"])

# =============================================================================
# PYDANTIC SCHEMAS
# =============================================================================

class ApproveClientRequest(BaseModel):
    staff_id: int
    client_id: int
    note: Optional[str] = None

class ApproveWorkerRequest(BaseModel):
    staff_id: int
    worker_id: int
    note: Optional[str] = None

class RejectKYCRequest(BaseModel):
    staff_id: int
    target_type: str  # 'CLIENT' hoặc 'WORKER'
    target_id: int
    reason: str

class ReportNoShowRequest(BaseModel):
    client_id: int
    shift_id: int
    worker_id: int
    reason: Optional[str] = "Sinh viên không đến nhận ca (bùng ca/bom ca)"

# =============================================================================
# ENDPOINTS (DÙNG DEF THƯỜNG ĐỂ KHÔNG BLOCK EVENT LOOP)
# =============================================================================

@router.post("/approve-client")
def approve_client(req: ApproveClientRequest, conn=Depends(get_db)):
    """
    Duyệt định danh KYC cho doanh nghiệp/quán F&B
    BẮT BUỘC: Gọi trực tiếp Stored Procedure PKG_ADMIN_KYC.APPROVE_CLIENT_KYC
    """
    cursor = conn.cursor()
    try:
        cursor.callproc(
            "PKG_ADMIN_KYC.APPROVE_CLIENT_KYC",
            [req.staff_id, req.client_id, req.note]
        )
        conn.commit()
        return {
            "success": True,
            "message": f"Duyệt KYC thành công cho doanh nghiệp #{req.client_id}!",
            "client_id": req.client_id
        }
    except oracledb.DatabaseError as e:
        conn.rollback()
        msg = extract_ora_error_message(e)
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=msg)
    finally:
        cursor.close()

@router.post("/approve-worker")
def approve_worker(req: ApproveWorkerRequest, conn=Depends(get_db)):
    """
    Duyệt định danh KYC cho sinh viên ứng viên
    BẮT BUỘC: Gọi trực tiếp Stored Procedure PKG_ADMIN_KYC.APPROVE_WORKER_KYC
    """
    cursor = conn.cursor()
    try:
        cursor.callproc(
            "PKG_ADMIN_KYC.APPROVE_WORKER_KYC",
            [req.staff_id, req.worker_id, req.note]
        )
        conn.commit()
        return {
            "success": True,
            "message": f"Duyệt KYC thành công cho sinh viên #{req.worker_id}!",
            "worker_id": req.worker_id
        }
    except oracledb.DatabaseError as e:
        conn.rollback()
        msg = extract_ora_error_message(e)
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=msg)
    finally:
        cursor.close()

@router.post("/reject-kyc")
def reject_kyc(req: RejectKYCRequest, conn=Depends(get_db)):
    """
    Từ chối hồ sơ KYC kèm lý do
    Gọi PKG_ADMIN_KYC.REJECT_KYC
    """
    cursor = conn.cursor()
    try:
        cursor.callproc(
            "PKG_ADMIN_KYC.REJECT_KYC",
            [req.staff_id, req.target_type.upper(), req.target_id, req.reason]
        )
        conn.commit()
        return {
            "success": True,
            "message": f"Đã từ chối KYC đối tượng {req.target_type} #{req.target_id}."
        }
    except oracledb.DatabaseError as e:
        conn.rollback()
        msg = extract_ora_error_message(e)
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=msg)
    finally:
        cursor.close()

@router.post("/report-no-show")
def report_no_show(req: ReportNoShowRequest, conn=Depends(get_db)):
    """
    Xử lý sinh viên bùng ca (bom ca):
    BẮT BUỘC: Gọi PKG_SHIFT_OPERATIONS.REPORT_NO_SHOW_PENALTY
    - Tự động trừ 20 điểm uy tín của sinh viên
    - Hoàn 100% tiền Escrow về ví của chủ quán
    - Cập nhật số lần bom ca vào WORKER_METADATA bằng JSON_TRANSFORM
    """
    cursor = conn.cursor()
    try:
        cursor.callproc(
            "PKG_SHIFT_OPERATIONS.REPORT_NO_SHOW_PENALTY",
            [req.client_id, req.shift_id, req.worker_id, req.reason]
        )
        conn.commit()
        return {
            "success": True,
            "message": f"Đã xử lý bom ca thành công cho ca #{req.shift_id}! Sinh viên #{req.worker_id} bị trừ 20 điểm uy tín; tiền Escrow đã được hoàn lại về ví của quán.",
            "shift_id": req.shift_id,
            "worker_id": req.worker_id
        }
    except oracledb.DatabaseError as e:
        conn.rollback()
        msg = extract_ora_error_message(e)
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=msg)
    finally:
        cursor.close()

@router.get("/incidents")
def get_incidents(conn=Depends(get_db)):
    """Lấy danh sách các sự cố / báo cáo bom ca từ View V_INCIDENT_REPORTS"""
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT 
                REPORT_ID, SHIFT_ID, SHIFT_TITLE, REPORTER_TYPE,
                REPORTER_ID, TARGET_ID, INCIDENT_TYPE, DESCRIPTION,
                STATUS, RESOLVED_BY_STAFF_ID, RESOLVED_BY_STAFF,
                PENALTY_POINTS, CREATED_AT
            FROM V_INCIDENT_REPORTS
            ORDER BY REPORT_ID DESC
        """)
        return rows_to_dicts(cursor)
    finally:
        cursor.close()
