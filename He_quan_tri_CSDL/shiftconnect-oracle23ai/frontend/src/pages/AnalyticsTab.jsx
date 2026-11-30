import React from 'react';
import {
  Trophy,
  TrendingUp,
  FileJson,
  Network,
  Users,
  Building2,
  Briefcase,
  Lock,
  ArrowRight,
} from 'lucide-react';
import { formatVND } from '../api/client';
import StatCard from '../components/StatCard';

export default function AnalyticsTab({ dashboardData, loading }) {
  if (loading && !dashboardData) {
    return (
      <div className="bg-white rounded-md border border-[#E2E8F0] p-12 text-center text-sm text-slate-500">
        Đang truy vấn Window Functions, JSON_TABLE và Property Graph từ Oracle Database 23ai...
      </div>
    );
  }

  const overview = dashboardData?.overview || {};
  const topWorkers = dashboardData?.top_workers || [];
  const clientSpending = dashboardData?.client_spending || [];
  const dailyRevenue = dashboardData?.daily_revenue || [];
  const monthlyJson = dashboardData?.monthly_history_json || [];
  const graphRecs = dashboardData?.graph_recommendations || [];

  const isDirectGraph = graphRecs.length > 0;

  return (
    <div className="space-y-6">
      {/* 4 Thẻ Tổng quan */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <StatCard
          label="Sinh viên đã xác thực KYC"
          value={`${overview.total_workers ?? 0} sinh viên`}
          subtext="Đủ điều kiện nhận ca trên hệ thống"
          icon={Users}
          badge="WORKERS"
          badgeColor="navy"
        />
        <StatCard
          label="Đối tác F&B đã xác thực"
          value={`${overview.total_clients ?? 0} doanh nghiệp`}
          subtext="Chuỗi cà phê, nhà hàng tại TP.HCM"
          icon={Building2}
          badge="CLIENTS"
          badgeColor="emerald"
        />
        <StatCard
          label="Số ca đang mở tuyển"
          value={`${overview.total_active_shifts ?? 0} ca`}
          subtext="Đã gắn chỉ mục Vector 384 chiều"
          icon={Briefcase}
          badge="OPEN SHIFTS"
          badgeColor="navy"
        />
        <StatCard
          label="Tổng tiền Escrow đang khóa"
          value={formatVND(overview.total_escrow_locked || 0)}
          subtext="Bảo vệ quyền lợi thanh toán 100%"
          icon={Lock}
          badge="ESCROW LOCKED"
          badgeColor="emerald"
        />
      </div>

      {/* Hàng 1: Khối 1 (Top Sinh viên RANK() OVER) & Khối 2 (Chi tiêu Đối tác + Doanh thu lũy kế SUM() OVER) */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Khối 1: Top Sinh viên uy tín (Window Function RANK() OVER) */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs flex flex-col justify-between">
          <div>
            <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
              <div className="flex items-center gap-2">
                <Trophy className="w-5 h-5 text-[#0F2942]" />
                <div>
                  <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                    1. Bảng xếp hạng Top Sinh viên Uy tín
                  </h3>
                  <p className="text-xs text-slate-500">
                    View <code className="font-mono">V_TOP_WORKERS_LEADERBOARD</code> • Window Function <code className="font-mono">RANK() OVER</code>
                  </p>
                </div>
              </div>
              <span className="text-[11px] font-mono px-2 py-0.5 rounded bg-slate-100 text-[#0F2942] border border-slate-200">
                RANK() OVER (ORDER BY REPUTATION DESC)
              </span>
            </div>

            <div className="overflow-x-auto border border-[#E2E8F0] rounded">
              <table className="w-full text-xs text-left">
                <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                  <tr>
                    <th className="py-2.5 px-3">Hạng</th>
                    <th className="py-2.5 px-3">Sinh viên</th>
                    <th className="py-2.5 px-3 text-right">Điểm uy tín</th>
                    <th className="py-2.5 px-3 text-right">Ca hoàn tất</th>
                    <th className="py-2.5 px-3 text-right">Tổng thu nhập</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[#E2E8F0]">
                  {topWorkers.map((w) => (
                    <tr key={w.worker_id} className="hover:bg-slate-50">
                      <td className="py-2.5 px-3 font-mono font-bold">
                        <span
                          className={`inline-flex items-center justify-center w-6 h-6 rounded text-xs ${
                            w.leaderboard_rank <= 3
                              ? 'bg-[#0F2942] text-white'
                              : 'bg-slate-100 text-slate-700'
                          }`}
                        >
                          #{w.leaderboard_rank}
                        </span>
                      </td>
                      <td className="py-2.5 px-3">
                        <div className="font-bold text-[#0F172A]">
                          {w.full_name}
                        </div>
                        <div className="text-[11px] font-mono text-slate-500">
                          ID #{w.worker_id} • {w.phone_number}
                        </div>
                      </td>
                      <td className="py-2.5 px-3 text-right font-mono font-bold tabular-nums">
                        <span
                          className={
                            w.reputation_score >= 95
                              ? 'text-emerald-700'
                              : w.reputation_score < 90
                              ? 'text-red-600'
                              : 'text-slate-900'
                          }
                        >
                          {w.reputation_score} / 100
                        </span>
                      </td>
                      <td className="py-2.5 px-3 text-right font-mono tabular-nums">
                        {w.completed_shifts} ca
                      </td>
                      <td className="py-2.5 px-3 text-right font-mono font-bold tabular-nums text-[#0F2942]">
                        {formatVND(w.total_earnings)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>

        {/* Khối 2: Chi tiêu Đối tác F&B & Doanh thu sàn lũy kế (Window Function DENSE_RANK & SUM() OVER) */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs space-y-5">
          <div>
            <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-3 border-b border-[#E2E8F0]">
              <div className="flex items-center gap-2">
                <TrendingUp className="w-5 h-5 text-[#0F2942]" />
                <div>
                  <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                    2. Chi tiêu Đối tác F&amp;B &amp; Doanh thu Sàn Lũy kế
                  </h3>
                  <p className="text-xs text-slate-500">
                    Window Functions: <code className="font-mono">DENSE_RANK() OVER</code> &amp; <code className="font-mono">SUM() OVER (ORDER BY TXN_DAY)</code>
                  </p>
                </div>
              </div>
              <span className="text-[11px] font-mono px-2 py-0.5 rounded bg-slate-100 text-[#0F2942] border border-slate-200">
                WINDOW ANALYTICS
              </span>
            </div>

            {/* Bảng 2A: Xếp hạng Chi tiêu Đối tác */}
            <div className="overflow-x-auto border border-[#E2E8F0] rounded mb-4">
              <table className="w-full text-xs text-left">
                <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                  <tr>
                    <th className="py-2 px-3">Hạng</th>
                    <th className="py-2 px-3">Doanh nghiệp F&amp;B</th>
                    <th className="py-2 px-3 text-right">Số ca đã đăng</th>
                    <th className="py-2 px-3 text-right">Tổng tiền khóa Escrow</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[#E2E8F0]">
                  {clientSpending.map((c) => (
                    <tr key={c.client_id} className="hover:bg-slate-50">
                      <td className="py-2 px-3 font-mono font-bold text-[#0F2942]">
                        #{c.spending_rank}
                      </td>
                      <td className="py-2 px-3">
                        <div className="font-bold text-[#0F172A]">
                          {c.company_name}
                        </div>
                        <div className="text-[11px] text-slate-500">
                          Đại diện: {c.contact_person}
                        </div>
                      </td>
                      <td className="py-2 px-3 text-right font-mono tabular-nums">
                        {c.total_posted_shifts} ca
                      </td>
                      <td className="py-2 px-3 text-right font-mono font-bold tabular-nums text-[#0F2942]">
                        {formatVND(c.total_escrow_locked)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {/* Bảng 2B: Doanh thu phí sàn lũy kế theo ngày (SUM() OVER) */}
            <div className="text-xs font-bold uppercase text-slate-600 mb-1.5">
              Doanh thu phí dịch vụ 10% lũy kế (View V_DAILY_PLATFORM_REVENUE)
            </div>
            <div className="overflow-x-auto border border-[#E2E8F0] rounded">
              <table className="w-full text-xs text-left">
                <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                  <tr>
                    <th className="py-2 px-3">Ngày giao dịch</th>
                    <th className="py-2 px-3 text-right">Số GD thu phí</th>
                    <th className="py-2 px-3 text-right">Phí thu trong ngày</th>
                    <th className="py-2 px-3 text-right">Lũy kế (SUM OVER)</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[#E2E8F0]">
                  {dailyRevenue.map((r, idx) => (
                    <tr key={idx} className="hover:bg-slate-50">
                      <td className="py-2 px-3 font-mono font-semibold">
                        {r.txn_day}
                      </td>
                      <td className="py-2 px-3 text-right font-mono tabular-nums">
                        {r.daily_txn_count}
                      </td>
                      <td className="py-2 px-3 text-right font-mono tabular-nums">
                        {formatVND(r.daily_fee_revenue)}
                      </td>
                      <td className="py-2 px-3 text-right font-mono font-bold tabular-nums text-emerald-700">
                        {formatVND(r.cumulative_revenue)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>

      {/* Hàng 2: Khối 3 (JSON_TABLE Monthly History) & Khối 4 (Property Graph GRAPH_TABLE) */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Khối 3: Thống kê hoạt động theo tháng bóc tách bằng JSON_TABLE */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs">
          <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
            <div className="flex items-center gap-2">
              <FileJson className="w-5 h-5 text-[#0F2942]" />
              <div>
                <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                  3. Thống kê Hoạt động Tháng bóc tách qua JSON_TABLE
                </h3>
                <p className="text-xs text-slate-500">
                  Phân rã mảng <code className="font-mono">$.monthly_history[*]</code> trong cột <code className="font-mono">JSON</code> native thành dòng quan hệ
                </p>
              </div>
            </div>
            <span className="text-[11px] font-mono px-2 py-0.5 rounded bg-slate-100 text-[#0F2942] border border-slate-200">
              JSON_TABLE(METADATA)
            </span>
          </div>

          <div className="overflow-x-auto border border-[#E2E8F0] rounded">
            <table className="w-full text-xs text-left">
              <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                <tr>
                  <th className="py-2.5 px-3">Kỳ tháng</th>
                  <th className="py-2.5 px-3">Sinh viên</th>
                  <th className="py-2.5 px-3 text-right">Số ca</th>
                  <th className="py-2.5 px-3 text-right">Thu nhập</th>
                  <th className="py-2.5 px-3 text-right">Bom ca</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#E2E8F0]">
                {monthlyJson.map((item, idx) => (
                  <tr key={idx} className="hover:bg-slate-50">
                    <td className="py-2 px-3 font-mono font-bold text-[#0F2942]">
                      {item.month_period}
                    </td>
                    <td className="py-2 px-3 font-semibold text-slate-900">
                      #{item.worker_id} — {item.full_name}
                    </td>
                    <td className="py-2 px-3 text-right font-mono tabular-nums">
                      {item.shifts_count} ca
                    </td>
                    <td className="py-2 px-3 text-right font-mono font-bold tabular-nums text-slate-900">
                      {formatVND(item.earnings)}
                    </td>
                    <td className="py-2 px-3 text-right font-mono tabular-nums">
                      {item.no_show_count}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Khối 4: Gợi ý đối tác F&B tương đồng từ Oracle 23ai Property Graph (GRAPH_TABLE) */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs flex flex-col justify-between">
          <div>
            <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
              <div className="flex items-center gap-2">
                <Network className="w-5 h-5 text-[#0F2942]" />
                <div>
                  <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                    4. Gợi ý Đối tác F&amp;B từ Property Graph (SQL/PGQ)
                  </h3>
                  <p className="text-xs text-slate-500">
                    Đồ thị <code className="font-mono">shift_network_graph</code> • Truy vấn <code className="font-mono">GRAPH_TABLE (... MATCH ...)</code>
                  </p>
                </div>
              </div>

              <span
                className={`text-[11px] font-mono font-bold px-2.5 py-0.5 rounded border ${
                  isDirectGraph
                    ? 'bg-emerald-50 text-emerald-800 border-emerald-200'
                    : 'bg-amber-50 text-amber-800 border-amber-200'
                }`}
              >
                {isDirectGraph
                  ? 'Nguồn: Oracle 23ai GRAPH_TABLE Trực tiếp'
                  : 'Nguồn: Fallback / Đồ thị rỗng'}
              </span>
            </div>

            {graphRecs.length === 0 ? (
              <div className="py-10 text-center text-xs text-slate-500 border border-dashed border-slate-200 rounded p-4">
                Chưa có đường đi đồ thị nào khớp mẫu MATCH hoặc đồ thị chưa có cạnh liên kết mới.
              </div>
            ) : (
              <div className="space-y-3">
                {graphRecs.map((rec, idx) => (
                  <div
                    key={idx}
                    className="p-3.5 rounded bg-[#F8FAFC] border border-[#E2E8F0] flex flex-col sm:flex-row sm:items-center justify-between gap-3"
                  >
                    <div className="space-y-1">
                      <div className="flex items-center gap-2 text-xs">
                        <span className="font-mono font-bold px-2 py-0.5 rounded bg-[#0F2942] text-white">
                          {rec.worker_name}
                        </span>
                        <span className="text-slate-500">đã hoàn thành tại</span>
                        <strong className="text-slate-900">
                          {rec.current_venue}
                        </strong>
                      </div>
                      <div className="text-[11px] text-slate-500 font-mono">
                        Đỉnh nguồn (CLIENT): {rec.current_venue} ({rec.completed_shift})
                      </div>
                    </div>

                    <div className="flex items-center gap-2 sm:text-right">
                      <ArrowRight className="w-4 h-4 text-[#0F2942] shrink-0 hidden sm:block" />
                      <div className="bg-white px-3 py-2 rounded border border-slate-300">
                        <div className="text-[10px] font-mono uppercase text-emerald-700 font-bold">
                          Gợi ý quán tương đồng (GRAPH_TABLE)
                        </div>
                        <div className="text-xs font-bold text-[#0F172A]">
                          {rec.recommended_venue}
                        </div>
                        <div className="text-[11px] font-mono text-slate-600">
                          {rec.recommended_shift} •{' '}
                          <strong>{formatVND(rec.hourly_pay)}/h</strong>
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>

          <div className="mt-4 pt-3 border-t border-slate-100 text-[11px] font-mono text-slate-500">
            MATCH (w IS WORKER)-[a1 IS WORKED_IN]-&gt;(s1 IS SHIFT)&lt;-[p1 IS POSTED_BY]-(c1 IS CLIENT)
          </div>
        </div>
      </div>
    </div>
  );
}
