import os
import re
import oracledb
from dotenv import load_dotenv

load_dotenv()

# Cấu hình oracledb Thin Mode:
# 1. Đọc thẳng CLOB thành kiểu str trong Python (tránh thao tác LOB locator thủ công)
# 2. oracledb >= 2.4 tự động decode kiểu JSON native sang dict trong Python
oracledb.defaults.fetch_lobs = False

DB_USER = os.getenv("DB_USER", "GIGWORK")
DB_PASSWORD = os.getenv("DB_PASSWORD", "GIGWORK")
DB_DSN = os.getenv("DB_DSN", "localhost:1521/FREEPDB1")
DB_POOL_MIN = int(os.getenv("DB_POOL_MIN", "2"))
DB_POOL_MAX = int(os.getenv("DB_POOL_MAX", "10"))

pool = None

def init_pool():
    """Khởi tạo Connection Pool kết nối tới Oracle Database 23ai (Thin Mode)"""
    global pool
    if pool is None:
        pool = oracledb.create_pool(
            user=DB_USER,
            password=DB_PASSWORD,
            dsn=DB_DSN,
            min=DB_POOL_MIN,
            max=DB_POOL_MAX,
            increment=1
        )

def close_pool():
    """Đóng Connection Pool khi ứng dụng tắt"""
    global pool
    if pool is not None:
        pool.close()
        pool = None

def get_db():
    """FastAPI Dependency cung cấp database connection từ pool"""
    if pool is None:
        init_pool()
    conn = pool.acquire()
    try:
        yield conn
    finally:
        pool.release(conn)

def rows_to_dicts(cursor) -> list:
    """Chuyển đổi các hàng trả về từ cursor thành danh sách dictionary với key chữ thường"""
    if not cursor.description:
        return []
    columns = [col[0].lower() for col in cursor.description]
    results = []
    for row in cursor.fetchall():
        row_dict = {}
        for col_name, val in zip(columns, row):
            # Nếu giá trị là LOB locator sót lại, đọc chuỗi
            if hasattr(val, "read"):
                val = val.read()
            row_dict[col_name] = val
        results.append(row_dict)
    return results

def extract_ora_error_message(e: Exception) -> str:
    """
    Trích xuất thông báo lỗi tiếng Việt sạch từ ngoại lệ oracledb.DatabaseError
    Ví dụ: 'ORA-20001: Sinh viên đã có ca làm việc khác trùng khung giờ!...'
    -> 'Sinh viên đã có ca làm việc khác trùng khung giờ!'
    """
    err_str = str(e)
    # Bắt mã lỗi tùy biến ORA-20xxx và giữ nguyên mã ORA-20xxx để Frontend hiển thị
    match_custom = re.search(r"ORA-(20\d{3}):\s*([^\n\r]+)", err_str)
    if match_custom:
        code = match_custom.group(1)
        msg = match_custom.group(2).strip()
        # Loại bỏ các chuỗi ORA- tiếp nối phía sau nếu có
        if "ORA-" in msg:
            msg = msg.split("ORA-")[0].strip()
        return f"ORA-{code}: {msg}"
    # Bắt mã lỗi ORA chung
    match_gen = re.search(r"ORA-(\d{5}):\s*([^\n\r]+)", err_str)
    if match_gen:
        msg = match_gen.group(2).strip()
        if "ORA-" in msg:
            msg = msg.split("ORA-")[0].strip()
        return f"[ORA-{match_gen.group(1)}] {msg}"
    return err_str
