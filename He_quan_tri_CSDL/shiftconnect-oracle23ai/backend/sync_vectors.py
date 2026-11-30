import os
import sys
import oracledb
from dotenv import load_dotenv

# Đảm bảo import được module ai_vector cùng thư mục
current_dir = os.path.dirname(os.path.abspath(__file__))
if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

from ai_vector import generate_embedding

load_dotenv()

DB_USER = os.getenv("DB_USER", "GIGWORK")
DB_PASSWORD = os.getenv("DB_PASSWORD", "GIGWORK")
DB_DSN = os.getenv("DB_DSN", "localhost:1521/FREEPDB1")

def sync_all_vectors():
    """
    Script độc lập duyệt toàn bộ ca làm trong JOB_SHIFTS và sinh viên trong WORKERS,
    tạo vector embedding ngữ nghĩa thật từ DESCRIPTION_TEXT / PROFILE_BIO
    và cập nhật đè lên cột DESC_VECTOR / BIO_VECTOR trên Oracle 23ai.
    """
    print("============================================================================")
    print("  BẮT ĐẦU ĐỒNG BỘ VECTOR AI THẬT VÀO ORACLE DATABASE 23ai (USER: GIGWORK)    ")
    print("============================================================================")
    print(f"-> Đang kết nối tới CSDL: {DB_USER}@{DB_DSN} (Thin Mode)...")

    conn = None
    try:
        conn = oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)
        cursor = conn.cursor()
        print("-> Kết nối thành công!")

        # ---------------------------------------------------------------------
        # 1. ĐỒNG BỘ VECTOR CHO BẢNG JOB_SHIFTS (DESC_VECTOR)
        # ---------------------------------------------------------------------
        print("\n[1/2] Đang đồng bộ vector cho bảng JOB_SHIFTS...")
        cursor.execute("SELECT SHIFT_ID, TITLE, DESCRIPTION_TEXT FROM JOB_SHIFTS")
        shifts = cursor.fetchall()

        shifts_updated = 0
        for shift_id, title, desc_text in shifts:
            # Kiểm tra bỏ qua nếu DESCRIPTION_TEXT bị NULL hoặc rỗng
            if not desc_text or not str(desc_text).strip():
                print(f"  - Bỏ qua ca #{shift_id} ('{title}'): Mô tả văn bản rỗng.")
                continue

            # Sinh vector embedding 384 chiều
            vec_arr = generate_embedding(str(desc_text))
            
            # Cập nhật vào Oracle 23ai
            cursor.execute(
                "UPDATE JOB_SHIFTS SET DESC_VECTOR = :vec WHERE SHIFT_ID = :shift_id",
                {"vec": vec_arr, "shift_id": shift_id}
            )
            shifts_updated += 1
            print(f"  + Đã cập nhật vector 384 chiều cho ca #{shift_id}: {title}")

        # ---------------------------------------------------------------------
        # 2. ĐỒNG BỘ VECTOR CHO BẢNG WORKERS (BIO_VECTOR)
        # ---------------------------------------------------------------------
        print("\n[2/2] Đang đồng bộ vector cho bảng WORKERS...")
        cursor.execute("SELECT WORKER_ID, FULL_NAME, PROFILE_BIO FROM WORKERS")
        workers = cursor.fetchall()

        workers_updated = 0
        for worker_id, full_name, bio_text in workers:
            # Kiểm tra bỏ qua nếu PROFILE_BIO bị NULL hoặc rỗng
            if not bio_text or not str(bio_text).strip():
                print(f"  - Bỏ qua sinh viên #{worker_id} ('{full_name}'): Giới thiệu bản thân rỗng.")
                continue

            # Sinh vector embedding 384 chiều
            vec_arr = generate_embedding(str(bio_text))

            cursor.execute(
                "UPDATE WORKERS SET BIO_VECTOR = :vec WHERE WORKER_ID = :worker_id",
                {"vec": vec_arr, "worker_id": worker_id}
            )
            workers_updated += 1
            print(f"  + Đã cập nhật vector 384 chiều cho sinh viên #{worker_id}: {full_name}")

        # BẮT BUỘC: Commit toàn bộ giao dịch cập nhật vector vào cơ sở dữ liệu
        conn.commit()
        print("\n============================================================================")
        print(f"  HOÀN TẤT ĐỒNG BỘ: Cập nhật {shifts_updated} ca làm & {workers_updated} hồ sơ sinh viên!    ")
        print("============================================================================")

    except Exception as e:
        if conn:
            conn.rollback()
        print(f"\n[LỖI ĐỒNG BỘ VECTOR]: {e}")
        raise
    finally:
        if conn:
            conn.close()

if __name__ == "__main__":
    sync_all_vectors()
