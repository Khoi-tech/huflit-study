import array
import math
from typing import Optional

_model = None
MODEL_NAME = "sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"

def get_embedding_model():
    """Tải model SentenceTransformer dạng Singleton/Lazy-load để tối ưu bộ nhớ"""
    global _model
    if _model is None:
        try:
            from sentence_transformers import SentenceTransformer
            print(f"[AI VECTOR] Đang khởi tạo mô hình AI: {MODEL_NAME}...")
            _model = SentenceTransformer(MODEL_NAME)
            print("[AI VECTOR] Khởi tạo mô hình embedding thành công (384 chiều).")
        except Exception as e:
            print(f"[CẢNH BÁO AI VECTOR] Chưa thể nạp sentence-transformers: {e}")
            _model = "FALLBACK"
    return _model

def generate_embedding(text: str) -> array.array:
    """
    Sinh vector embedding 384 chiều từ văn bản tự nhiên (hỗ trợ tốt tiếng Việt).
    Đầu ra được chuẩn hóa L2 và đóng gói dạng array.array('f', ...) 
    để bind trực tiếp vào cột kiểu VECTOR(384, FLOAT32) trên Oracle Database 23ai.
    """
    clean_text = (text or "").strip()
    if not clean_text:
        clean_text = "thông tin việc làm thời vụ sinh viên"

    model = get_embedding_model()
    if model != "FALLBACK" and model is not None:
        # encode trả về vector numpy float32, normalize_embeddings=True đảm bảo chuẩn L2
        vec = model.encode(clean_text, normalize_embeddings=True).tolist()
        return array.array("f", vec)
    else:
        # Cơ chế fallback sinh vector chuẩn hóa 384 chiều nếu chưa có môi trường torch/transformers
        dim = 384
        seed = sum(ord(c) for c in clean_text[:50])
        raw = [math.sin(seed * 1.37 + i * 0.29) for i in range(1, dim + 1)]
        norm = math.sqrt(max(sum(x * x for x in raw), 1e-6))
        normalized = [round(x / norm, 6) for x in raw]
        return array.array("f", normalized)
