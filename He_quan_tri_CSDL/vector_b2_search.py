# -*- coding: utf-8 -*-
"""
CHƯƠNG TRÌNH 2: TÌM KIẾM NGỮ NGHĨA (SEMANTIC SEARCH) VỚI ORACLE AI VECTOR SEARCH
Tài liệu: Ghi chú buổi học 09 - Môn HQT CSDL (HUFLIT)
"""

import sys
sys.stdout.reconfigure(encoding='utf-8')
sys.stdin.reconfigure(encoding='utf-8')
import array
import oracledb
from light_embed import TextEmbedding

# 1. Khởi tạo mô hình embedding (cùng loại model với lúc lưu dữ liệu)
print("=" * 65)
print(" CHƯƠNG TRÌNH TƯ VẤN KHÓA HỌC DỰA TRÊN NGỮ NGHĨA (AI VECTOR SEARCH)")
print("=" * 65)
print("1. Đang tải model embedding...")
model = TextEmbedding("sentence-transformers/all-MiniLM-L6-v2")

# Thông tin kết nối CSDL Oracle 23ai
USERNAME = "sv_lab"
PASSWORD = "Password123"
DSN = "localhost:1521/SCHOOLDB"

# 2. Người dùng nhập nhu cầu học tập
print("-" * 65)
user_query = input(
    "Nhập mong muốn hoặc sở thích học tập của bạn:\n"
    "(Ví dụ: 'Tôi muốn học tài chính doanh nghiệp' hoặc 'Tôi thích lập trình phần mềm')\n"
    ">>> "
)

if not user_query.strip():
    print("Bạn chưa nhập nội dung tìm kiếm!")
    exit()

try:
    # 3. Vector hóa câu truy vấn của người dùng
    print("\n2. Đang vector hóa câu hỏi của bạn...")
    vector_embedding = model.encode(user_query)

    # Chuyển đổi về list 1 chiều
    if hasattr(vector_embedding, "tolist"):
        vector_embedding = vector_embedding.tolist()
    if isinstance(vector_embedding, list) and isinstance(vector_embedding[0], list):
        vector_embedding = vector_embedding[0]

    # Chuyển sang array float32 ('f')
    vector_array = array.array("f", vector_embedding)

    # 4. Kết nối CSDL Oracle
    connection = oracledb.connect(user=USERNAME, password=PASSWORD, dsn=DSN)
    cursor = connection.cursor()

    # 5. Câu truy vấn tìm kiếm Vector tương đồng nhất bằng khoảng cách COSINE
    sql = """
    SELECT 
        course_code, 
        course_name, 
        course_description,
        VECTOR_DISTANCE(description_vector, :1, COSINE) AS distance_score
    FROM courses
    WHERE description_vector IS NOT NULL
    ORDER BY distance_score ASC
    FETCH FIRST 3 ROWS ONLY
    """

    cursor.execute(sql, [vector_array])

    print("\n" + "=" * 65)
    print(f" KẾT QUẢ TÌM KIẾM CHO: '{user_query}'")
    print("=" * 65)

    found = False
    rank = 1
    for row in cursor:
        found = True
        code, name, desc, score = row
        c_code = code if code else "N/A"
        print(f"\nTOP {rank}: [{c_code}] {name}")
        print(f"📖 Mô tả       : {desc}")
        print(f"🎯 Khoảng cách : {score:.4f} (Điểm Cosine càng nhỏ nghĩa là càng sát nghĩa)")
        print("-" * 65)
        rank += 1

    if not found:
        print("Không tìm thấy khóa học nào phù hợp trong cơ sở dữ liệu.")

except oracledb.Error as e:
    error_obj, = e.args
    print(f"Lỗi cơ sở dữ liệu Oracle: {error_obj.message}")
except Exception as e:
    print(f"Đã xảy ra lỗi: {e}")
finally:
    if "cursor" in locals():
        cursor.close()
    if "connection" in locals():
        connection.close()
