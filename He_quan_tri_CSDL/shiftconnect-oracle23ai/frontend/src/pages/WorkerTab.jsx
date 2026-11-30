import React, { useState, useEffect, useMemo } from 'react';
import {
  UserCheck,
  Search,
  Sparkles,
  FileJson,
  ShieldAlert,
  CheckCircle2,
  MapPin,
  Clock,
  Wallet,
  Award,
  AlertOctagon,
  X,
  CalendarCheck,
  Terminal,
  RotateCcw,
} from 'lucide-react';
import { api, formatVND, formatDateTime } from '../api/client';
import StatCard from '../components/StatCard';
import JsonViewerModal from '../components/JsonViewerModal';

const QUICK_SEARCH_QUERIES = [
  'pha chế cà phê ca tối cuối tuần',
  'phục vụ nhà hàng tiệc omotenashi',
  'bán trà sữa ca sáng',
  'setup bàn tiệc sự kiện hội thảo',
];

export default function WorkerTab({
  workers,
  selectedWorkerId,
  setSelectedWorkerId,
  shifts,
  bookings,
  onRefreshAll,
  onNotify,
}) {
  const selectedWorker = useMemo(
    () =>
      workers.find((w) => Number(w.worker_id) === Number(selectedWorkerId)) ||
      workers[0] ||
      null,
    [workers, selectedWorkerId]
  );

  // State tìm kiếm Vector AI 384 chiều
  const [searchQuery, setSearchQuery] = useState('');
  const [semanticResults, setSemanticResults] = useState(null);
  const [searching, setSearching] = useState(false);
  const [applyingShiftId, setApplyingShiftId] = useState(null);

  // State Banner lỗi Oracle DB nội bộ (KHÔNG tự ẩn khi gặp ORA-20xxx, chỉ đóng khi bấm X)
  const [inlineOracleAlert, setInlineOracleAlert] = useState(null);

  // State JSON Metadata native của sinh viên đang chọn
  const [workerMetadata, setWorkerMetadata] = useState(null);
  const [loadingMeta, setLoadingMeta] = useState(false);
  const [isJsonModalOpen, setIsJsonModalOpen] = useState(false);

  // Tự động tải JSON Metadata từ bảng WORKER_METADATA mỗi khi đổi sinh viên hoặc sau khi cập nhật dữ liệu
  useEffect(() => {
    if (!selectedWorker) return;
    let cancelled = false;
    setLoadingMeta(true);
    api
      .getWorkerMetadata(selectedWorker.worker_id)
      .then((data) => {
        if (!cancelled) setWorkerMetadata(data);
      })
      .catch(() => {
        if (!cancelled) setWorkerMetadata(null);
      })
      .finally(() => {
        if (!cancelled) setLoadingMeta(false);
      });
    return () => {
      cancelled = true;
    };
  }, [selectedWorker?.worker_id, selectedWorker?.no_show_count, selectedWorker?.reputation_score]);

  // Danh sách ca đã nhận của sinh viên đang chọn
  const myBookings = useMemo(() => {
    if (!selectedWorker) return [];
    return bookings.filter(
      (b) => Number(b.worker_id) === Number(selectedWorker.worker_id)
    );
  }, [bookings, selectedWorker]);

  // Thực thi tìm kiếm ngữ nghĩa Vector AI (384 chiều)
  const runSemanticSearch = async (queryText) => {
    const q = (queryText ?? searchQuery).trim();
    if (!q) {
      setSemanticResults(null);
      return;
    }
    setSearchQuery(q);
    setSearching(true);
    try {
      const results = await api.semanticSearchShifts(q);
      setSemanticResults(results);
    } catch (err) {
      onNotify({
        type: 'error',
        oraCode: err.oraCode || 'ORA-20000',
        title: 'Lỗi truy vấn AI Vector Search',
        message: err.message,
        sourceObject: 'VECTOR_DISTANCE(DESC_VECTOR, :q_vec, COSINE)',
      });
    } finally {
      setSearching(false);
    }
  };

  const resetSearch = () => {
    setSearchQuery('');
    setSemanticResults(null);
  };

  // Xử lý Sinh viên bấm "Nhận ca ngay" (INSERT INTO V_SHIFT_BOOKING)
  const handleApplyShift = async (shift) => {
    if (!selectedWorker) return;
    setApplyingShiftId(shift.shift_id);

    try {
      const res = await api.applyShift({
        worker_id: Number(selectedWorker.worker_id),
        shift_id: Number(shift.shift_id),
        notes: `Sinh viên ${selectedWorker.full_name} nhận ca qua ứng dụng Web`,
      });

      await onRefreshAll();
      if (semanticResults) {
        const refreshedSemantic = await api
          .semanticSearchShifts(searchQuery)
          .catch(() => null);
        if (refreshedSemantic) setSemanticResults(refreshedSemantic);
      }

      const successAlert = {
        type: 'success',
        oraCode: 'TRG_IOI_SHIFT_BOOKING',
        title: 'Nhận ca làm việc thành công qua View V_SHIFT_BOOKING',
        message: `${res.message} (Ca: "${shift.title}" tại ${shift.company_name})`,
        sourceObject:
          'INSERT INTO V_SHIFT_BOOKING -> TRG_IOI_SHIFT_BOOKING -> PKG_SHIFT_OPERATIONS.APPLY_SHIFT',
      };
      setInlineOracleAlert(successAlert);
      onNotify(successAlert);
    } catch (err) {
      const oraCode = err.oraCode || 'ORA-20001';
      const errAlert = {
        type: 'error',
        oraCode,
        title:
          oraCode === 'ORA-20001'
            ? 'COMPOUND TRIGGER CHẶN NHẬN CA TRÙNG KHUNG GIỜ (ORA-20001)'
            : `Oracle Database 23ai từ chối nhận ca (${oraCode})`,
        message: err.message,
        shiftAttempted: `#${shift.shift_id} — ${shift.title} (${formatDateTime(
          shift.start_time
        )} → ${formatDateTime(shift.end_time)})`,
        sourceObject:
          oraCode === 'ORA-20001'
            ? 'TRG_SHIFT_APP_OVERLAP_CHECK (COMPOUND TRIGGER trên bảng SHIFT_APPLICATIONS)'
            : 'TRG_IOI_SHIFT_BOOKING / PKG_SHIFT_OPERATIONS.APPLY_SHIFT',
      };
      // Lưu cố định banner lỗi ngay trong Tab Sinh viên (KHÔNG tự ẩn)
      setInlineOracleAlert(errAlert);
      onNotify(errAlert);
    } finally {
      setApplyingShiftId(null);
    }
  };

  // Danh sách ca hiển thị (nếu đang tìm kiếm ngữ nghĩa thì hiện kết quả Vector, ngược lại hiện toàn bộ ca)
  const displayedShifts = semanticResults !== null ? semanticResults : shifts;

  const metaObj = workerMetadata?.metadata || {};
  const metaSummary = metaObj.summary || {};
  const metaHistory = Array.isArray(metaObj.monthly_history)
    ? metaObj.monthly_history
    : [];
  const metaIncidents = Array.isArray(metaObj.incident_history)
    ? metaObj.incident_history
    : [];

  return (
    <div className="space-y-6">
      {/* Khối 1: Bộ chọn Sinh viên & Thẻ Hồ sơ Tín nhiệm + JSON Metadata */}
      <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 pb-4 border-b border-[#E2E8F0]">
          <div className="flex items-center gap-3">
            <div className="p-2.5 rounded bg-[#0F2942] text-white">
              <UserCheck className="w-5 h-5" />
            </div>
            <div>
              <h2 className="text-base font-bold text-[#0F172A]">
                Cổng Nhân sự Thời vụ / Sinh viên (AI Vector Search &amp; Đặt ca)
              </h2>
              <p className="text-xs text-slate-500">
                Tìm kiếm ngữ nghĩa 384 chiều với VECTOR_DISTANCE(..., COSINE) và kiểm chứng Compound Trigger chống trùng giờ
              </p>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <label className="text-xs font-semibold text-slate-600 uppercase">
              Sinh viên đang chọn:
            </label>
            <select
              value={selectedWorker?.worker_id || ''}
              onChange={(e) => setSelectedWorkerId(Number(e.target.value))}
              className="px-3 py-2 rounded border border-slate-300 bg-white text-sm font-semibold text-[#0F172A] focus:outline-none focus:border-[#0F2942]"
            >
              {workers.map((w) => (
                <option key={w.worker_id} value={w.worker_id}>
                  #{w.worker_id} — {w.full_name} (Uy tín: {w.reputation_score}/100 • {w.kyc_status})
                </option>
              ))}
            </select>

            <button
              type="button"
              onClick={() => setIsJsonModalOpen(true)}
              className="inline-flex items-center gap-1.5 px-3 py-2 rounded bg-[#0F2942] hover:bg-[#1E3A5F] text-white text-xs font-semibold transition cursor-pointer"
            >
              <FileJson className="w-3.5 h-3.5" />
              <span>Modal JSON Raw</span>
            </button>
          </div>
        </div>

        {selectedWorker && (
          <>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4 pt-4">
              <StatCard
                label="Điểm Uy tín (Trust Score)"
                value={`${selectedWorker.reputation_score} / 100`}
                subtext={
                  selectedWorker.reputation_score < 100
                    ? 'Bị trừ 20 điểm cho mỗi lần vi phạm bom ca (No-Show)'
                    : 'Hồ sơ tín nhiệm hoàn hảo — Ưu tiên nhận ca'
                }
                icon={Award}
                badge={`KYC: ${selectedWorker.kyc_status}`}
                badgeColor={
                  selectedWorker.kyc_status === 'VERIFIED' ? 'emerald' : 'amber'
                }
                valueClassName={
                  selectedWorker.reputation_score >= 85
                    ? 'text-emerald-700'
                    : selectedWorker.reputation_score >= 60
                    ? 'text-amber-700'
                    : 'text-red-700'
                }
              />
              <StatCard
                label="Số lần Bom ca (No-Show)"
                value={`${selectedWorker.no_show_count} lần`}
                subtext={`CCCD: ${selectedWorker.citizen_id} • SĐT: ${selectedWorker.phone_number}`}
                icon={ShieldAlert}
                badge="NO_SHOW_COUNT"
                badgeColor={selectedWorker.no_show_count > 0 ? 'red' : 'slate'}
                valueClassName={
                  selectedWorker.no_show_count > 0 ? 'text-red-600' : 'text-[#0F172A]'
                }
              />
              <StatCard
                label="Số dư Ví Sinh viên"
                value={formatVND(selectedWorker.wallet_balance)}
                subtext={selectedWorker.profile_bio}
                icon={Wallet}
                badge="WALLET_BALANCE"
                badgeColor="navy"
              />
            </div>

            {/* Khung xem trực tiếp Lịch sử JSON Metadata (Cột JSON native Oracle 23ai) */}
            <div className="mt-4 p-4 rounded bg-[#F8FAFC] border border-[#E2E8F0]">
              <div className="flex flex-wrap items-center justify-between gap-2 pb-2.5 mb-3 border-b border-slate-200">
                <div className="flex items-center gap-2">
                  <FileJson className="w-4 h-4 text-[#0F2942]" />
                  <span className="text-xs font-bold uppercase tracking-wider text-[#0F2942]">
                    Lịch sử JSON Metadata Bản địa (Bảng WORKER_METADATA • Kiểu JSON Native 23ai)
                  </span>
                </div>
                <span className="text-[11px] font-mono text-slate-500">
                  GET /api/entities/workers/{selectedWorker.worker_id}/metadata
                </span>
              </div>

              {loadingMeta ? (
                <div className="text-xs text-slate-500 py-2">
                  Đang tải dữ liệu JSON native từ Oracle 23ai...
                </div>
              ) : (
                <div className="grid grid-cols-1 lg:grid-cols-12 gap-4 items-start">
                  {/* Tóm tắt Trường học & Summary trong JSON */}
                  <div className="lg:col-span-5 space-y-2 text-xs">
                    <div className="bg-white p-3 rounded border border-slate-200 space-y-1">
                      <div>
                        <span className="text-slate-500">Trường ĐH:</span>{' '}
                        <strong className="text-slate-900">
                          {metaObj.university || '—'}
                        </strong>
                      </div>
                      <div>
                        <span className="text-slate-500">Chuyên ngành:</span>{' '}
                        <strong className="text-slate-900">
                          {metaObj.major || '—'} (Năm {metaObj.student_year || '—'})
                        </strong>
                      </div>
                      <div className="flex flex-wrap items-center gap-2 pt-1 font-mono">
                        <span className="px-2 py-0.5 rounded bg-slate-100 border border-slate-200">
                          Tổng thu nhập JSON: <strong>{formatVND(metaSummary.total_earnings || 0)}</strong>
                        </span>
                        <span
                          className={`px-2 py-0.5 rounded border ${
                            (metaSummary.no_show_total || 0) > 0
                              ? 'bg-red-50 text-red-800 border-red-200 font-bold'
                              : 'bg-emerald-50 text-emerald-800 border-emerald-200'
                          }`}
                        >
                          $.summary.no_show_total: {metaSummary.no_show_total ?? 0}
                        </span>
                      </div>
                    </div>

                    {metaIncidents.length > 0 && (
                      <div className="bg-red-50 p-2.5 rounded border border-red-200 text-xs">
                        <div className="font-bold text-red-900 mb-1">
                          Nhật ký bom ca cập nhật tự động bởi JSON_TRANSFORM:
                        </div>
                        {metaIncidents.map((inc, idx) => (
                          <div key={idx} className="font-mono text-[11px] text-red-800">
                            • Ca #{inc.shift_id} ({inc.incident_type}): -{inc.penalty_points} điểm lúc {inc.reported_at}
                          </div>
                        ))}
                      </div>
                    )}
                  </div>

                  {/* Bảng $.monthly_history[*] đọc trực tiếp từ cột JSON */}
                  <div className="lg:col-span-7 overflow-x-auto bg-white rounded border border-slate-200">
                    <table className="w-full text-xs text-left">
                      <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-slate-200">
                        <tr>
                          <th className="py-1.5 px-3">Tháng ($.monthly_history)</th>
                          <th className="py-1.5 px-3 text-right">Số ca hoàn thành</th>
                          <th className="py-1.5 px-3 text-right">Thu nhập tháng</th>
                          <th className="py-1.5 px-3 text-right">Số lần bom ca</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-slate-200">
                        {metaHistory.map((m, idx) => (
                          <tr key={idx}>
                            <td className="py-1.5 px-3 font-mono font-semibold text-[#0F2942]">
                              {m.month}
                            </td>
                            <td className="py-1.5 px-3 text-right font-mono tabular-nums">
                              {m.shifts_count} ca
                            </td>
                            <td className="py-1.5 px-3 text-right font-mono tabular-nums font-medium">
                              {formatVND(m.earnings)}
                            </td>
                            <td className="py-1.5 px-3 text-right font-mono tabular-nums">
                              {m.no_show_count}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}
            </div>
          </>
        )}
      </div>

      {/* Khối 2: KHUNG THÔNG BÁO PHẢN HỒI ORACLE DB NỔI BẬT (GIỮ CỐ ĐỊNH KHI GẶP LỖI ORA-20001) */}
      {inlineOracleAlert && (
        <div
          className={`rounded-md border-2 p-5 shadow-md ${
            inlineOracleAlert.type === 'error'
              ? 'bg-[#FEF2F2] border-red-600 text-[#0F172A]'
              : 'bg-[#ECFDF5] border-emerald-600 text-[#0F172A]'
          }`}
        >
          <div className="flex items-start justify-between gap-4">
            <div className="flex items-start gap-3.5">
              <div
                className={`p-2.5 rounded text-white shrink-0 ${
                  inlineOracleAlert.type === 'error'
                    ? 'bg-red-600'
                    : 'bg-emerald-700'
                }`}
              >
                {inlineOracleAlert.type === 'error' ? (
                  <AlertOctagon className="w-6 h-6" />
                ) : (
                  <CheckCircle2 className="w-6 h-6" />
                )}
              </div>

              <div className="space-y-1.5">
                <div className="flex flex-wrap items-center gap-2">
                  <span
                    className={`inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded text-xs font-mono font-bold uppercase ${
                      inlineOracleAlert.type === 'error'
                        ? 'bg-red-700 text-white'
                        : 'bg-emerald-800 text-white'
                    }`}
                  >
                    <Terminal className="w-3.5 h-3.5" />
                    MÃ LỖI ORACLE DB: {inlineOracleAlert.oraCode}
                  </span>
                  <span className="text-xs sm:text-sm font-bold uppercase tracking-wide text-slate-900">
                    {inlineOracleAlert.title}
                  </span>
                </div>

                <div
                  className={`text-base sm:text-lg font-bold ${
                    inlineOracleAlert.type === 'error'
                      ? 'text-red-900'
                      : 'text-emerald-950'
                  }`}
                >
                  &ldquo;{inlineOracleAlert.message}&rdquo;
                </div>

                {inlineOracleAlert.shiftAttempted && (
                  <div className="text-xs font-mono text-slate-700">
                    Ca vừa bấm nhận: <strong>{inlineOracleAlert.shiftAttempted}</strong>
                  </div>
                )}

                <div className="text-xs font-mono text-slate-600 pt-1 flex flex-wrap items-center gap-x-4 gap-y-1">
                  <span>
                    Nguồn thực thi: <strong>{inlineOracleAlert.sourceObject}</strong>
                  </span>
                  {inlineOracleAlert.oraCode === 'ORA-20001' && (
                    <span className="text-red-800 font-semibold">
                      • Pha AFTER STATEMENT đã phát hiện giao thoa thời gian (START_TIME &lt; v_target_end AND END_TIME &gt; v_target_start)
                    </span>
                  )}
                </div>
              </div>
            </div>

            <button
              onClick={() => setInlineOracleAlert(null)}
              className="p-1.5 rounded hover:bg-black/10 text-slate-700 cursor-pointer shrink-0"
              title="Đóng khung cảnh báo"
            >
              <X className="w-5 h-5" />
            </button>
          </div>
        </div>
      )}

      {/* Khối 3: Lịch ca đã nhận của Sinh viên đang chọn */}
      {myBookings.length > 0 && (
        <div className="bg-white rounded-md border border-[#E2E8F0] p-4 shadow-2xs">
          <div className="flex items-center justify-between mb-2.5">
            <div className="flex items-center gap-2 text-xs font-bold uppercase tracking-wider text-[#0F2942]">
              <CalendarCheck className="w-4 h-4" />
              <span>
                Các ca làm việc {selectedWorker?.full_name} đã đăng ký ({myBookings.length} ca)
              </span>
            </div>
            <span className="text-[11px] font-mono text-slate-500">
              Dùng để đối chiếu khung giờ khi test Compound Trigger ORA-20001
            </span>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-2.5">
            {myBookings.map((b) => (
              <div
                key={b.application_id}
                className="p-2.5 rounded bg-[#F8FAFC] border border-slate-200 text-xs flex items-center justify-between gap-2"
              >
                <div>
                  <div className="font-bold text-[#0F172A]">
                    Ca #{b.shift_id}: {b.shift_title}
                  </div>
                  <div className="font-mono text-[11px] text-slate-600 mt-0.5">
                    {formatDateTime(b.start_time)} → {formatDateTime(b.end_time)}
                  </div>
                </div>
                <span
                  className={`font-mono text-[10px] font-bold px-2 py-0.5 rounded border shrink-0 ${
                    b.application_status === 'NO_SHOW'
                      ? 'bg-red-50 text-red-800 border-red-200'
                      : 'bg-emerald-50 text-emerald-800 border-emerald-200'
                  }`}
                >
                  {b.application_status}
                </span>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Khối 4: Thanh Tìm kiếm ngữ nghĩa AI Vector Search & Danh sách Ca làm việc */}
      <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs space-y-5">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-3 pb-4 border-b border-[#E2E8F0]">
          <div>
            <div className="flex items-center gap-2">
              <Sparkles className="w-5 h-5 text-[#0F2942]" />
              <h3 className="text-base font-bold text-[#0F172A]">
                Tìm kiếm Ngữ nghĩa AI Vector Search (Oracle 23ai VECTOR_DISTANCE)
              </h3>
            </div>
            <p className="text-xs text-slate-500 mt-0.5">
              Model: <code className="font-mono">paraphrase-multilingual-MiniLM-L12-v2</code> (384 chiều, FLOAT32, khoảng cách COSINE)
            </p>
          </div>

          <span className="text-xs font-mono px-2.5 py-1 rounded bg-slate-100 text-[#0F2942] border border-slate-200 self-start md:self-auto">
            {semanticResults !== null
              ? `Đang hiển thị Top ${displayedShifts.length} kết quả khớp ngữ nghĩa AI`
              : `Đang hiển thị toàn bộ ${displayedShifts.length} ca làm việc`}
          </span>
        </div>

        {/* Form Search + Quick Pills */}
        <div className="space-y-3">
          <form
            onSubmit={(e) => {
              e.preventDefault();
              runSemanticSearch(searchQuery);
            }}
            className="flex flex-col sm:flex-row gap-2"
          >
            <div className="relative flex-1">
              <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder="Nhập nhu cầu tìm việc bằng tiếng Việt tự nhiên (VD: pha chế cà phê ca tối cuối tuần)..."
                className="w-full pl-10 pr-4 py-2.5 rounded border border-slate-300 text-sm focus:outline-none focus:border-[#0F2942]"
              />
            </div>

            <button
              type="submit"
              disabled={searching}
              className="px-5 py-2.5 rounded bg-[#0F2942] hover:bg-[#1E3A5F] text-white text-sm font-semibold transition flex items-center justify-center gap-2 cursor-pointer disabled:opacity-50"
            >
              <Sparkles className="w-4 h-4" />
              <span>{searching ? 'Đang tính Cosine...' : 'Tìm bằng AI Vector'}</span>
            </button>

            {semanticResults !== null && (
              <button
                type="button"
                onClick={resetSearch}
                className="px-4 py-2.5 rounded bg-slate-100 hover:bg-slate-200 text-slate-700 text-sm font-semibold border border-slate-300 transition flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <RotateCcw className="w-4 h-4" />
                <span>Xem tất cả ca</span>
              </button>
            )}
          </form>

          {/* 4 Nút gợi ý bấm nhanh */}
          <div className="flex flex-wrap items-center gap-2">
            <span className="text-xs font-semibold text-slate-500">
              Gợi ý truy vấn AI nhanh:
            </span>
            {QUICK_SEARCH_QUERIES.map((qText, idx) => (
              <button
                key={idx}
                type="button"
                onClick={() => runSemanticSearch(qText)}
                className={`text-xs px-3 py-1 rounded-full border transition cursor-pointer ${
                  searchQuery === qText && semanticResults !== null
                    ? 'bg-[#0F2942] text-white border-[#0F2942] font-semibold'
                    : 'bg-[#F8FAFC] hover:bg-slate-100 text-slate-700 border-slate-300'
                }`}
              >
                &ldquo;{qText}&rdquo;
              </button>
            ))}
          </div>
        </div>

        {/* Danh sách Ca làm việc */}
        {displayedShifts.length === 0 ? (
          <div className="py-12 text-center text-sm text-slate-500 border border-dashed border-slate-200 rounded">
            Không tìm thấy ca làm việc nào phù hợp.
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {displayedShifts.map((shift) => {
              const hasSimilarity =
                shift.similarity_score !== undefined &&
                shift.similarity_score !== null;
              const similarity = hasSimilarity
                ? Number(shift.similarity_score)
                : null;

              const alreadyApplied = myBookings.some(
                (b) =>
                  Number(b.shift_id) === Number(shift.shift_id) &&
                  b.application_status !== 'CANCELLED'
              );

              // Kiểm tra xem ca này có giao thoa khung giờ với ca nào sinh viên đã nhận không (để gắn nhãn gợi ý test Trigger)
              const overlappingBooking = myBookings.find((b) => {
                if (Number(b.shift_id) === Number(shift.shift_id)) return false;
                if (
                  !['APPLIED', 'ACCEPTED', 'CHECKED_IN'].includes(
                    b.application_status
                  )
                )
                  return false;
                const s1 = new Date(b.start_time).getTime();
                const e1 = new Date(b.end_time).getTime();
                const s2 = new Date(shift.start_time).getTime();
                const e2 = new Date(shift.end_time).getTime();
                return s1 < e2 && e1 > s2;
              });

              return (
                <div
                  key={shift.shift_id}
                  className={`rounded-md border p-4 flex flex-col justify-between transition ${
                    overlappingBooking
                      ? 'bg-amber-50/40 border-amber-300'
                      : 'bg-white border-[#E2E8F0] hover:border-slate-300'
                  }`}
                >
                  <div>
                    {/* Top Row: ID, Category, Status & Similarity Badge */}
                    <div className="flex flex-wrap items-center justify-between gap-2 mb-2.5">
                      <div className="flex items-center gap-1.5">
                        <span className="font-mono text-xs font-bold px-2 py-0.5 rounded bg-[#0F2942] text-white">
                          Ca #{shift.shift_id}
                        </span>
                        <span className="font-mono text-[11px] font-semibold px-2 py-0.5 rounded bg-slate-100 text-slate-700 border border-slate-200">
                          {shift.category}
                        </span>
                        <span
                          className={`font-mono text-[11px] font-bold px-2 py-0.5 rounded border ${
                            shift.status === 'OPEN'
                              ? 'bg-emerald-50 text-emerald-800 border-emerald-200'
                              : 'bg-slate-100 text-slate-600 border-slate-300'
                          }`}
                        >
                          {shift.status}
                        </span>
                      </div>

                      {hasSimilarity && (
                        <div className="flex items-center gap-1.5 bg-[#0F2942] text-white px-2.5 py-1 rounded text-xs font-mono font-bold">
                          <Sparkles className="w-3.5 h-3.5 text-amber-300" />
                          <span>Độ khớp AI: {similarity.toFixed(2)}%</span>
                        </div>
                      )}
                    </div>

                    {/* Thanh tiến trình % Độ khớp AI Cosine */}
                    {hasSimilarity && (
                      <div className="mb-3 bg-slate-100 p-2 rounded border border-slate-200">
                        <div className="flex items-center justify-between text-[11px] font-mono text-slate-600 mb-1">
                          <span>
                            Cosine Similarity: <strong>{similarity.toFixed(2)}%</strong>
                          </span>
                          <span>
                            VECTOR_DISTANCE: <strong>{shift.distance_cosine}</strong>
                          </span>
                        </div>
                        <div className="w-full h-2 bg-slate-200 rounded-full overflow-hidden">
                          <div
                            className="h-full bg-[#0F2942] rounded-full transition-all"
                            style={{
                              width: `${Math.max(8, Math.min(100, similarity))}%`,
                            }}
                          />
                        </div>
                      </div>
                    )}

                    {/* Tiêu đề & Tên quán */}
                    <h4 className="text-sm sm:text-base font-bold text-[#0F172A] leading-snug">
                      {shift.title}
                    </h4>
                    <div className="text-xs font-semibold text-[#1E3A5F] mt-0.5">
                      {shift.company_name}
                    </div>

                    {/* Địa chỉ & Khung giờ */}
                    <div className="mt-2.5 space-y-1 text-xs text-slate-600">
                      <div className="flex items-start gap-1.5">
                        <MapPin className="w-3.5 h-3.5 text-slate-400 shrink-0 mt-0.5" />
                        <span>{shift.address}</span>
                      </div>
                      <div className="flex items-center gap-1.5 font-mono text-[#0F172A]">
                        <Clock className="w-3.5 h-3.5 text-[#0F2942] shrink-0" />
                        <span>
                          {formatDateTime(shift.start_time)} →{' '}
                          {formatDateTime(shift.end_time)}
                        </span>
                      </div>
                    </div>

                    {/* Mô tả chi tiết */}
                    {shift.description_text && (
                      <p className="mt-2.5 text-xs text-slate-600 bg-[#F8FAFC] p-2.5 rounded border border-slate-200 leading-relaxed">
                        {shift.description_text}
                      </p>
                    )}

                    {/* Gợi ý nếu ca này trùng khung giờ với ca đã nhận */}
                    {overlappingBooking && !alreadyApplied && (
                      <div className="mt-2.5 p-2 rounded bg-amber-100/80 border border-amber-300 text-[11px] font-mono text-amber-950 flex items-center gap-1.5">
                        <ShieldAlert className="w-4 h-4 text-amber-800 shrink-0" />
                        <span>
                          Ca này trùng khung giờ với Ca #{overlappingBooking.shift_id} đã nhận! Bấm &ldquo;Nhận ca ngay&rdquo; để demo Compound Trigger chặn lỗi <strong>ORA-20001</strong>.
                        </span>
                      </div>
                    )}
                  </div>

                  {/* Footer: Lương/giờ, Escrow & Nút Nhận ca ngay */}
                  <div className="mt-4 pt-3 border-t border-[#E2E8F0] flex items-center justify-between gap-3">
                    <div>
                      <div className="text-sm sm:text-base font-bold text-[#0F2942] font-mono tabular-nums">
                        {formatVND(shift.hourly_rate)} / giờ
                      </div>
                      <div className="text-[11px] font-mono text-slate-500 tabular-nums">
                        Escrow đã khóa: {formatVND(shift.total_escrow_amount)} •{' '}
                        {shift.slots_required} slot
                      </div>
                    </div>

                    {alreadyApplied ? (
                      <span className="inline-flex items-center gap-1 px-3 py-2 rounded bg-emerald-50 text-emerald-800 border border-emerald-200 text-xs font-bold">
                        <CheckCircle2 className="w-3.5 h-3.5" />
                        Đã nhận ca này
                      </span>
                    ) : (
                      <button
                        type="button"
                        onClick={() => handleApplyShift(shift)}
                        disabled={applyingShiftId === shift.shift_id}
                        className={`px-4 py-2 rounded text-xs font-semibold text-white transition cursor-pointer disabled:opacity-50 ${
                          overlappingBooking
                            ? 'bg-red-700 hover:bg-red-800'
                            : 'bg-[#0F2942] hover:bg-[#1E3A5F]'
                        }`}
                      >
                        {applyingShiftId === shift.shift_id
                          ? 'Đang gửi Oracle DB...'
                          : overlappingBooking
                          ? 'Nhận ca (Test Trigger ORA-20001)'
                          : 'Nhận ca ngay'}
                      </button>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>

      {/* Modal xem chi tiết JSON Metadata native */}
      <JsonViewerModal
        isOpen={isJsonModalOpen}
        onClose={() => setIsJsonModalOpen(false)}
        title="Hồ sơ JSON Metadata Bản địa (Oracle Database 23ai)"
        entityName={selectedWorker?.full_name || ''}
        metadataRecord={workerMetadata}
        loading={loadingMeta}
      />
    </div>
  );
}
