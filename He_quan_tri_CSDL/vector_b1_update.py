# -*- coding: utf-8 -*-
"""
CHƯƠNG TRÌNH 1: TẠO VECTOR EMBEDDING VÀ CẬP NHẬT VÀO ORACLE DATABASE 23ai
Tài liệu: Ghi chú buổi học 09 - Môn HQT CSDL (HUFLIT)
"""

import sys
sys.stdout.reconfigure(encoding='utf-8')
import array
import oracledb
from light_embed import TextEmbedding

# 1. Khởi tạo mô hình AI Embedding (chuyển văn bản thành vector 384 chiều)
print("1. Đang tải mô hình embedding: sentence-transformers/all-MiniLM-L6-v2...")
model = TextEmbedding("sentence-transformers/all-MiniLM-L6-v2")

# 2. Cấu hình thông tin kết nối tới CSDL Oracle 23ai
USERNAME = "sv_lab"
PASSWORD = "Password123"
DSN = "localhost:1521/SCHOOLDB"

try:
    print(f"2. Đang kết nối tới Oracle Database ({DSN})...")
    connection = oracledb.connect(user=USERNAME, password=PASSWORD, dsn=DSN)
    print("   -> Kết nối thành công!")

    cursor = connection.cursor()

    # 3. Lấy danh sách các môn học và đoạn mô tả
    sql_select = """
    SELECT course_id, course_description 
    FROM courses 
    WHERE course_description IS NOT NULL
    """
    cursor.execute(sql_select)
    rows = cursor.fetchall()
    print(f"\n3. Tìm thấy {len(rows)} môn học cần tạo vector embedding.")

    update_data = []
    for row in rows:
        course_id, description = row
        print(f"   - Đang vector hóa môn ID {course_id}...")
        
        # Tạo vector embedding từ mô tả khóa học
        vector_embedding = model.encode(description)
        
        # Đảm bảo vector trả về dưới dạng danh sách (list) 1 chiều
        if hasattr(vector_embedding, "tolist"):
            vector_embedding = vector_embedding.tolist()
        if isinstance(vector_embedding, list) and isinstance(vector_embedding[0], list):
            vector_embedding = vector_embedding[0]
            
        # Chuyển đổi thành array kiểu float32 ('f') theo chuẩn Oracle VECTOR
        vector_array = array.array("f", vector_embedding)
        
        # Thêm vào mảng tham số: [vector, course_id]
        update_data.append((vector_array, course_id))

    # 4. Cập nhật hàng loạt vector vào cột description_vector
    sql_update = """
    UPDATE courses 
    SET description_vector = :1 
    WHERE course_id = :2
    """
    cursor.executemany(sql_update, update_data)
    connection.commit()
    print("\n4. CHÚC MỪNG: Cập nhật vector thành công cho toàn bộ các môn học vào CSDL!")

except oracledb.Error as e:
    error_obj, = e.args
    print(f"Lỗi cơ sở dữ liệu Oracle: {error_obj.message}")
    if "connection" in locals():
        connection.rollback()
except Exception as e:
    print(f"Đã xảy ra lỗi: {e}")
finally:
    if "cursor" in locals():
        cursor.close()
    if "connection" in locals():
        connection.close()
        print("Đã đóng kết nối cơ sở dữ liệu.")
