import os
from contextlib import asynccontextmanager
from fastapi import FastAPI, Request, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import oracledb

from db import init_pool, close_pool, extract_ora_error_message
from routers import admin, shifts, analytics, entities

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Quản lý vòng đời ứng dụng FastAPI: Khởi tạo & Đóng Connection Pool"""
    print("[SERVER STARTUP] Đang khởi tạo Oracle Database 23ai Connection Pool...")
    try:
        init_pool()
        print("[SERVER STARTUP] Connection Pool khởi tạo thành công (Thin Mode).")
    except Exception as e:
        print(f"[CẢNH BÁO DB] Chưa thể kết nối tới Oracle PDB ngay lúc khởi động: {e}")
        print("  -> Vui lòng kiểm tra file .env hoặc đảm bảo Oracle Service đang chạy.")
    yield
    print("[SERVER SHUTDOWN] Đang đóng Oracle Connection Pool...")
    close_pool()
    print("[SERVER SHUTDOWN] Connection Pool đã đóng an toàn.")

# Khởi tạo ứng dụng FastAPI
app = FastAPI(
    title="ShiftConnect API - Oracle Database 23ai Backend",
    description="Backend API Gateway cho Nền tảng kết nối nhân sự thời vụ ShiftConnect. "
                "Tuân thủ nghiêm ngặt nguyên tắc Logic nằm hoàn toàn ở DB (PL/SQL Packages, Triggers, Views, AI Vector Search, Property Graph).",
    version="1.0.0",
    lifespan=lifespan
)

# Cấu hình CORS cho phép React Vite Frontend kết nối
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "http://127.0.0.1:5173",
        "http://localhost:3000",
    ],
    allow_origin_regex=r"https?://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Global Exception Handler cho các lỗi oracledb.DatabaseError chưa được bắt cục bộ
@app.exception_handler(oracledb.DatabaseError)
def oracle_database_exception_handler(request: Request, exc: oracledb.DatabaseError):
    clean_msg = extract_ora_error_message(exc)
    return JSONResponse(
        status_code=status.HTTP_400_BAD_REQUEST,
        content={
            "success": False,
            "error_type": "OracleDatabaseError",
            "detail": clean_msg
        }
    )

# Đăng ký các Router nghiệp vụ
app.include_router(admin.router)
app.include_router(shifts.router)
app.include_router(analytics.router)
app.include_router(entities.router)

@app.get("/")
def root():
    return {
        "app": "ShiftConnect API",
        "version": "1.0.0",
        "database": "Oracle Database 23ai (Thin Mode)",
        "db_schema": os.getenv("DB_USER", "GIGWORK"),
        "status": "RUNNING",
        "docs_url": "/docs"
    }

if __name__ == "__main__":
    import uvicorn
    host = os.getenv("APP_HOST", "0.0.0.0")
    port = int(os.getenv("APP_PORT", "8000"))
    uvicorn.run("main:app", host=host, port=port, reload=True)
