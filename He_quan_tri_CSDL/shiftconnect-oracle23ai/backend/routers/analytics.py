from fastapi import APIRouter, Depends
import oracledb
from db import get_db, rows_to_dicts

router = APIRouter(prefix="/api/analytics", tags=["Analytics & Graph"])

@router.get("/dashboard")
def get_analytics_dashboard(conn=Depends(get_db)):
    """
    Dashboard tổng hợp dữ liệu thời gian thực:
    1. Bảng xếp hạng Top sinh viên từ View V_TOP_WORKERS_LEADERBOARD (Window Function RANK() OVER)
    2. Chi tiêu đối tác F&B từ View V_CLIENT_SPENDING_SUMMARY (DENSE_RANK() OVER)
    3. Doanh thu phí sàn tích lũy từ View V_DAILY_PLATFORM_REVENUE (SUM() OVER)
    4. Thống kê ca đang mở tuyển từ View V_ACTIVE_SHIFT_SUMMARY
    5. Bóc tách lịch sử làm việc hàng tháng bằng truy vấn JSON_TABLE
    6. Gợi ý quán F&B tương đồng bằng Oracle 23ai GRAPH_TABLE (dùng từ khóa 'IS', KHÔNG dùng ':')
    """
    cursor = conn.cursor()
    response_data = {
        "top_workers": [],
        "client_spending": [],
        "daily_revenue": [],
        "active_shifts_summary": [],
        "monthly_history_json": [],
        "graph_recommendations": [],
        "overview": {
            "total_workers": 0,
            "total_clients": 0,
            "total_active_shifts": 0,
            "total_escrow_locked": 0
        }
    }

    try:
        # 1. Top Workers Leaderboard
        cursor.execute("""
            SELECT 
                WORKER_ID, FULL_NAME, PHONE_NUMBER, REPUTATION_SCORE,
                WALLET_BALANCE, COMPLETED_SHIFTS, TOTAL_EARNINGS, LEADERBOARD_RANK
            FROM V_TOP_WORKERS_LEADERBOARD
            ORDER BY LEADERBOARD_RANK ASC
            FETCH FIRST 10 ROWS ONLY
        """)
        response_data["top_workers"] = rows_to_dicts(cursor)

        # 2. Client Spending Summary
        cursor.execute("""
            SELECT 
                CLIENT_ID, COMPANY_NAME, CONTACT_PERSON, REPUTATION_SCORE,
                TOTAL_POSTED_SHIFTS, TOTAL_ESCROW_LOCKED, SPENDING_RANK
            FROM V_CLIENT_SPENDING_SUMMARY
            ORDER BY SPENDING_RANK ASC
            FETCH FIRST 10 ROWS ONLY
        """)
        response_data["client_spending"] = rows_to_dicts(cursor)

        # 3. Daily Revenue Trend (Window Cumulative Sum)
        cursor.execute("""
            SELECT 
                TO_CHAR(TXN_DAY, 'YYYY-MM-DD') AS TXN_DAY,
                DAILY_FEE_REVENUE, DAILY_TXN_COUNT, CUMULATIVE_REVENUE
            FROM V_DAILY_PLATFORM_REVENUE
            ORDER BY TXN_DAY ASC
        """)
        response_data["daily_revenue"] = rows_to_dicts(cursor)

        # 4. Active Shifts Summary
        cursor.execute("""
            SELECT 
                SHIFT_ID, TITLE, COMPANY_NAME, ADDRESS, CATEGORY,
                START_TIME, END_TIME, HOURLY_RATE, SLOTS_REQUIRED,
                FILLED_SLOTS, REMAINING_SLOTS
            FROM V_ACTIVE_SHIFT_SUMMARY
            ORDER BY SHIFT_ID DESC
        """)
        response_data["active_shifts_summary"] = rows_to_dicts(cursor)

        # 5. Phân rã mảng monthly_history bằng JSON_TABLE
        cursor.execute("""
            SELECT 
                w.WORKER_ID,
                w.FULL_NAME,
                jt.MONTH_PERIOD,
                jt.SHIFTS_COUNT,
                jt.EARNINGS,
                jt.NO_SHOW_COUNT
            FROM WORKERS w
            JOIN WORKER_METADATA wm ON w.WORKER_ID = wm.WORKER_ID,
            JSON_TABLE(wm.METADATA, '$.monthly_history[*]'
                COLUMNS (
                    MONTH_PERIOD   VARCHAR2(10) PATH '$.month',
                    SHIFTS_COUNT   NUMBER       PATH '$.shifts_count',
                    EARNINGS       NUMBER       PATH '$.earnings',
                    NO_SHOW_COUNT  NUMBER       PATH '$.no_show_count'
                )
            ) jt
            ORDER BY jt.MONTH_PERIOD DESC, w.WORKER_ID
            FETCH FIRST 15 ROWS ONLY
        """)
        response_data["monthly_history_json"] = rows_to_dicts(cursor)

        # 6. Truy vấn Property Graph bằng GRAPH_TABLE (Dùng từ khóa IS, KHÔNG dùng dấu :)
        try:
            graph_sql = """
                SELECT 
                    gt.WORKER_NAME,
                    gt.CURRENT_VENUE,
                    gt.COMPLETED_SHIFT,
                    gt.RECOMMENDED_VENUE,
                    gt.RECOMMENDED_SHIFT,
                    gt.HOURLY_PAY
                FROM GRAPH_TABLE (
                    shift_network_graph
                    MATCH (w IS WORKER)-[a1 IS WORKED_IN]->(s1 IS SHIFT)<-[p1 IS POSTED_BY]-(c1 IS CLIENT),
                          (w2 IS WORKER)-[a2 IS WORKED_IN]->(s2 IS SHIFT)<-[p2 IS POSTED_BY]-(c2 IS CLIENT)
                    WHERE c2.CLIENT_ID <> c1.CLIENT_ID
                    COLUMNS (
                        w.FULL_NAME AS WORKER_NAME,
                        c1.COMPANY_NAME AS CURRENT_VENUE,
                        s1.TITLE AS COMPLETED_SHIFT,
                        c2.COMPANY_NAME AS RECOMMENDED_VENUE,
                        s2.TITLE AS RECOMMENDED_SHIFT,
                        s2.HOURLY_RATE AS HOURLY_PAY
                    )
                ) gt
                FETCH FIRST 8 ROWS ONLY
            """
            cursor.execute(graph_sql)
            response_data["graph_recommendations"] = rows_to_dicts(cursor)
        except Exception as ge:
            print(f"[THÔNG BÁO GRAPH_TABLE] Đồ thị chưa khởi tạo hoặc rỗng: {ge}")
            response_data["graph_recommendations"] = []

        # 7. Tính số liệu tổng quan (Overview counters)
        cursor.execute("SELECT COUNT(*) FROM WORKERS WHERE KYC_STATUS = 'VERIFIED'")
        row = cursor.fetchone()
        response_data["overview"]["total_workers"] = row[0] if row else 0

        cursor.execute("SELECT COUNT(*) FROM BUSINESS_CLIENTS WHERE KYC_STATUS = 'VERIFIED'")
        row = cursor.fetchone()
        response_data["overview"]["total_clients"] = row[0] if row else 0

        cursor.execute("SELECT COUNT(*) FROM JOB_SHIFTS WHERE STATUS = 'OPEN'")
        row = cursor.fetchone()
        response_data["overview"]["total_active_shifts"] = row[0] if row else 0

        cursor.execute("SELECT NVL(SUM(TOTAL_ESCROW_AMOUNT), 0) FROM JOB_SHIFTS WHERE STATUS IN ('OPEN', 'FILLED', 'IN_PROGRESS')")
        row = cursor.fetchone()
        response_data["overview"]["total_escrow_locked"] = row[0] if row else 0

        return response_data
    finally:
        cursor.close()
