from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, status
import oracledb
from db import get_db, rows_to_dicts

router = APIRouter(prefix="/api/entities", tags=["Entities (Workers, Clients, Staff)"])

@router.get("/workers")
def get_all_workers(
    kyc_status: Optional[str] = None,
    conn=Depends(get_db)
):
    """
    Lấy danh sách sinh viên từ View V_WORKERS.
    CHỌN TƯỜNG MINH CÁC CỘT (loại trừ BLOB và VECTOR để tránh lỗi serialize JSON).
    """
    cursor = conn.cursor()
    try:
        query = """
            SELECT 
                WORKER_ID, FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL,
                DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE,
                NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, CREATED_AT
            FROM V_WORKERS
            WHERE 1=1
        """
        params = {}
        if kyc_status:
            query += " AND KYC_STATUS = :st"
            params["st"] = kyc_status.upper()

        query += " ORDER BY WORKER_ID ASC"
        cursor.execute(query, params)
        return rows_to_dicts(cursor)
    finally:
        cursor.close()

@router.get("/clients")
def get_all_clients(
    kyc_status: Optional[str] = None,
    conn=Depends(get_db)
):
    """Lấy danh sách các đối tác doanh nghiệp F&B từ View V_BUSINESS_CLIENTS"""
    cursor = conn.cursor()
    try:
        query = """
            SELECT 
                CLIENT_ID, COMPANY_NAME, CONTACT_PERSON, PHONE_NUMBER,
                EMAIL, ADDRESS, LATITUDE, LONGITUDE, WALLET_BALANCE,
                REPUTATION_SCORE, KYC_STATUS, CREATED_AT
            FROM V_BUSINESS_CLIENTS
            WHERE 1=1
        """
        params = {}
        if kyc_status:
            query += " AND KYC_STATUS = :st"
            params["st"] = kyc_status.upper()

        query += " ORDER BY CLIENT_ID ASC"
        cursor.execute(query, params)
        return rows_to_dicts(cursor)
    finally:
        cursor.close()

@router.get("/staff")
def get_all_staff(conn=Depends(get_db)):
    """Lấy danh sách nhân sự vận hành từ View V_ADMIN_STAFF"""
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT 
                STAFF_ID, FULL_NAME, EMAIL, PHONE_NUMBER, ROLE,
                STATUS, CREATED_AT
            FROM V_ADMIN_STAFF
            ORDER BY STAFF_ID ASC
        """)
        return rows_to_dicts(cursor)
    finally:
        cursor.close()

@router.get("/workers/{worker_id}/metadata")
def get_worker_metadata(worker_id: int, conn=Depends(get_db)):
    """Lấy dữ liệu JSON metadata chi tiết của sinh viên từ bảng WORKER_METADATA"""
    cursor = conn.cursor()
    try:
        cursor.execute(
            "SELECT WORKER_ID, METADATA, UPDATED_AT FROM WORKER_METADATA WHERE WORKER_ID = :id",
            {"id": worker_id}
        )
        row = cursor.fetchone()
        if not row:
            raise HTTPException(status_code=404, detail="Không tìm thấy metadata cho sinh viên này")
        
        meta_val = row[1]
        # oracledb decode native JSON sang dict tự động
        return {
            "worker_id": row[0],
            "metadata": meta_val,
            "updated_at": row[2]
        }
    finally:
        cursor.close()

@router.get("/clients/{client_id}/metadata")
def get_client_metadata(client_id: int, conn=Depends(get_db)):
    """Lấy dữ liệu JSON metadata chi tiết của đối tác từ bảng CLIENT_METADATA"""
    cursor = conn.cursor()
    try:
        cursor.execute(
            "SELECT CLIENT_ID, METADATA, UPDATED_AT FROM CLIENT_METADATA WHERE CLIENT_ID = :id",
            {"id": client_id}
        )
        row = cursor.fetchone()
        if not row:
            raise HTTPException(status_code=404, detail="Không tìm thấy metadata cho doanh nghiệp này")
        return {
            "client_id": row[0],
            "metadata": row[1],
            "updated_at": row[2]
        }
    finally:
        cursor.close()
