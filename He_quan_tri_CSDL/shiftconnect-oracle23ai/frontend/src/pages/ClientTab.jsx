import React, { useState, useMemo } from 'react';
import {
  Building2,
  Wallet,
  ShieldCheck,
  Award,
  PlusCircle,
  Lock,
  AlertTriangle,
  ArrowDownLeft,
  ArrowUpRight,
  Clock,
  Users,
  FileText,
  Sparkles,
} from 'lucide-react';
import { api, formatVND, formatDateTime } from '../api/client';
import StatCard from '../components/StatCard';

// Helper tạo chuỗi datetime-local (YYYY-MM-DDTHH:mm) cho ngày mai
function getTomorrowTime(hour, minute = 0) {
  const d = new Date();
  d.setDate(d.getDate() + 1);
  d.setHours(hour, minute, 0, 0);
  const pad = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(
    d.getHours()
  )}:${pad(d.getMinutes())}`;
}

const CATEGORIES = [
  { value: 'F&B_CAFE', label: 'F&B_CAFE — Quán Cà phê / Trà sữa' },
  { value: 'F&B_RESTAURANT', label: 'F&B_RESTAURANT — Nhà hàng Dining' },
  { value: 'F&B_KITCHEN', label: 'F&B_KITCHEN — Phụ bếp / Chế biến' },
  { value: 'F&B_FAST_FOOD', label: 'F&B_FAST_FOOD — Ẩm thực nhanh' },
  { value: 'EVENT', label: 'EVENT — Sự kiện / Hội thảo' },
];

export default function ClientTab({
  clients,
  selectedClientId,
  setSelectedClientId,
  bookings,
  escrowTxns,
  onRefreshAll,
  onNotify,
}) {
  const selectedClient = useMemo(
    () =>
      clients.find((c) => Number(c.client_id) === Number(selectedClientId)) ||
      clients[0] ||
      null,
    [clients, selectedClientId]
  );

  // State Form Đăng ca tuyển gấp (Có sẵn mặc định 18:00 - 22:00 ngày mai để demo nhanh)
  const [title, setTitle] = useState('Barista ca tối cuối tuần Highlands Hàm Nghi');
  const [category, setCategory] = useState('F&B_CAFE');
  const [startTime, setStartTime] = useState(() => getTomorrowTime(18, 0));
  const [endTime, setEndTime] = useState(() => getTomorrowTime(22, 0));
  const [slots, setSlots] = useState(1);
  const [hourlyRate, setHourlyRate] = useState(40000);
  const [descriptionText, setDescriptionText] = useState(
    'Pha chế cafe phin truyền thống, trà sen vàng và freeze đá xay ca tối cuối tuần. Yêu cầu tác phong nhanh nhẹn, lịch sự, quán hỗ trợ đồng phục tạp dề.'
  );
  const [submittingShift, setSubmittingShift] = useState(false);
  const [reportingId, setReportingId] = useState(null);
  const [filterBySelectedClient, setFilterBySelectedClient] = useState(false);

  // Tính nháp số giờ và số tiền Escrow sẽ khóa ngay trên giao diện
  const draftCalculation = useMemo(() => {
    const st = new Date(startTime);
    const et = new Date(endTime);
    if (isNaN(st.getTime()) || isNaN(et.getTime()) || et <= st) {
      return { hours: 0, totalEscrow: 0, valid: false };
    }
    const hours = Math.round(((et - st) / (1000 * 60 * 60)) * 100) / 100;
    const totalEscrow = Math.round(Number(slots || 0) * hours * Number(hourlyRate || 0));
    return {
      hours,
      totalEscrow,
      valid: hours > 0 && Number(slots) > 0 && Number(hourlyRate) > 0,
    };
  }, [startTime, endTime, slots, hourlyRate]);

  // Nạp nhanh mẫu ca chuẩn hoặc mẫu ca trùng giờ để demo trên lớp
  const applyPreset = (type) => {
    if (type === 'standard') {
      setTitle('Barista ca tối cuối tuần Highlands Hàm Nghi');
      setCategory('F&B_CAFE');
      setStartTime(getTomorrowTime(18, 0));
      setEndTime(getTomorrowTime(22, 0));
      setSlots(1);
      setHourlyRate(40000);
      setDescriptionText(
        'Pha chế cafe phin truyền thống, trà sen vàng và freeze đá xay ca tối cuối tuần. Yêu cầu tác phong nhanh nhẹn, lịch sự, quán hỗ trợ đồng phục tạp dề.'
      );
    } else if (type === 'overlap') {
      setTitle('Phục vụ & Pha chế ca đêm (Ca giao thoa 19:00 - 23:00)');
      setCategory('F&B_CAFE');
      setStartTime(getTomorrowTime(19, 0));
      setEndTime(getTomorrowTime(23, 0));
      setSlots(1);
      setHourlyRate(35000);
      setDescriptionText(
        'Hỗ trợ phục vụ bàn, bưng bê đồ uống và dọn quầy bar khung giờ tối muộn 19:00 đến 23:00. Phù hợp sinh viên làm thêm ca tối.'
      );
    }
  };

  // Xử lý submit Đăng ca & Khóa tiền Escrow
  const handleCreateShift = async (e) => {
    e.preventDefault();
    if (!selectedClient) return;

    setSubmittingShift(true);
    try {
      const payload = {
        client_id: Number(selectedClient.client_id),
        title: title.trim(),
        category,
        start_time: startTime,
        end_time: endTime,
        slots: Number(slots),
        hourly_rate: Number(hourlyRate),
        description_text: descriptionText.trim(),
      };

      const res = await api.createShift(payload);
      await onRefreshAll();

      onNotify({
        type: 'success',
        oraCode: 'PKG_SHIFT_OPERATIONS',
        title: 'Đăng ca & Khóa tiền ký quỹ Escrow thành công',
        message: `${res.message} Đã khóa ${formatVND(
          draftCalculation.totalEscrow
        )} từ ví của "${selectedClient.company_name}" và sinh Vector AI 384 chiều!`,
        sourceObject: 'PKG_SHIFT_OPERATIONS.POST_SHIFT_AND_LOCK_ESCROW + VECTOR(384, FLOAT32)',
      });
    } catch (err) {
      onNotify({
        type: 'error',
        oraCode: err.oraCode || 'ORA-20011',
        title: 'Oracle DB từ chối giao dịch đăng ca',
        message: err.message,
        sourceObject: 'PKG_SHIFT_OPERATIONS.POST_SHIFT_AND_LOCK_ESCROW',
      });
    } finally {
      setSubmittingShift(false);
    }
  };

  // Xử lý Báo bom ca (No-Show)
  const handleReportNoShow = async (booking) => {
    setReportingId(booking.application_id);
    try {
      const payload = {
        client_id: Number(booking.client_id),
        shift_id: Number(booking.shift_id),
        worker_id: Number(booking.worker_id),
        reason: `Sinh viên ${booking.worker_name} vắng mặt không lý do tại ca "${booking.shift_title}" (Chủ quán báo bom ca)`,
      };

      const res = await api.reportNoShow(payload);
      await onRefreshAll();

      onNotify({
        type: 'success',
        oraCode: 'REPORT_NO_SHOW_PENALTY',
        title: 'Đã thực thi chế tài xử phạt bom ca & Hoàn tiền Escrow',
        message: res.message,
        sourceObject:
          'PKG_SHIFT_OPERATIONS.REPORT_NO_SHOW_PENALTY + JSON_TRANSFORM(WORKER_METADATA)',
      });
    } catch (err) {
      onNotify({
        type: 'error',
        oraCode: err.oraCode || 'ORA-20050',
        title: 'Lỗi khi xử lý báo cáo bom ca',
        message: err.message,
        sourceObject: 'PKG_SHIFT_OPERATIONS.REPORT_NO_SHOW_PENALTY',
      });
    } finally {
      setReportingId(null);
    }
  };

  const displayedBookings = useMemo(() => {
    if (!filterBySelectedClient || !selectedClient) return bookings;
    return bookings.filter(
      (b) => Number(b.client_id) === Number(selectedClient.client_id)
    );
  }, [bookings, filterBySelectedClient, selectedClient]);

  const displayedEscrow = useMemo(() => {
    if (!filterBySelectedClient || !selectedClient) return escrowTxns;
    return escrowTxns.filter(
      (t) => Number(t.client_id) === Number(selectedClient.client_id)
    );
  }, [escrowTxns, filterBySelectedClient, selectedClient]);

  return (
    <div className="space-y-6">
      {/* Khối 1: Bộ chọn Doanh nghiệp & 3 Thẻ chỉ số */}
      <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 pb-4 border-b border-[#E2E8F0]">
          <div className="flex items-center gap-3">
            <div className="p-2.5 rounded bg-[#0F2942] text-white">
              <Building2 className="w-5 h-5" />
            </div>
            <div>
              <h2 className="text-base font-bold text-[#0F172A]">
                Cổng Quản trị Doanh nghiệp F&amp;B / Sự kiện
              </h2>
              <p className="text-xs text-slate-500">
                Chọn doanh nghiệp để đăng ca khóa tiền ký quỹ Escrow và quản lý nhân sự nhận ca
              </p>
            </div>
          </div>

          <div className="flex flex-col sm:flex-row sm:items-center gap-2">
            <label className="text-xs font-semibold text-slate-600 uppercase">
              Doanh nghiệp đang chọn:
            </label>
            <select
              value={selectedClient?.client_id || ''}
              onChange={(e) => setSelectedClientId(Number(e.target.value))}
              className="px-3 py-2 rounded border border-slate-300 bg-white text-sm font-semibold text-[#0F172A] focus:outline-none focus:border-[#0F2942]"
            >
              {clients.map((c) => (
                <option key={c.client_id} value={c.client_id}>
                  #{c.client_id} — {c.company_name} ({c.kyc_status})
                </option>
              ))}
            </select>
          </div>
        </div>

        {selectedClient && (
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4 pt-4">
            <StatCard
              label="Số dư ví Doanh nghiệp"
              value={formatVND(selectedClient.wallet_balance)}
              subtext={`Địa chỉ: ${selectedClient.address}`}
              icon={Wallet}
              badge="WALLET_BALANCE"
              badgeColor="navy"
            />
            <StatCard
              label="Trạng thái Định danh KYC"
              value={
                selectedClient.kyc_status === 'VERIFIED'
                  ? 'ĐÃ XÁC THỰC (VERIFIED)'
                  : selectedClient.kyc_status === 'PENDING'
                  ? 'CHỜ DUYỆT (PENDING)'
                  : selectedClient.kyc_status
              }
              subtext={
                selectedClient.kyc_status === 'VERIFIED'
                  ? 'Đủ điều kiện đăng ca và khóa tiền Escrow'
                  : 'Cần Nhân viên An duyệt KYC ở Tab 3 trước khi đăng ca'
              }
              icon={ShieldCheck}
              badge={selectedClient.kyc_status}
              badgeColor={
                selectedClient.kyc_status === 'VERIFIED' ? 'emerald' : 'amber'
              }
              valueClassName={
                selectedClient.kyc_status === 'VERIFIED'
                  ? 'text-emerald-700'
                  : 'text-amber-700'
              }
            />
            <StatCard
              label="Điểm Tín nhiệm Đối tác"
              value={`${selectedClient.reputation_score} / 100`}
              subtext={`Đại diện: ${selectedClient.contact_person} (${selectedClient.phone_number})`}
              icon={Award}
              badge="REPUTATION"
              badgeColor="emerald"
            />
          </div>
        )}
      </div>

      {/* Khối 2: Form Đăng ca tuyển gấp & Danh sách Đơn sinh viên nhận ca */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Cột trái (5 cols): Form Đăng ca khóa tiền Escrow */}
        <div className="lg:col-span-5 bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs">
          <div className="flex items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
            <div className="flex items-center gap-2">
              <PlusCircle className="w-5 h-5 text-[#0F2942]" />
              <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                Đăng ca tuyển gấp &amp; Khóa Escrow
              </h3>
            </div>
            <span className="text-[11px] font-mono px-2 py-0.5 rounded bg-slate-100 text-slate-700 border border-slate-200">
              POST /api/shifts
            </span>
          </div>

          {/* Nút nạp mẫu nhanh để demo */}
          <div className="mb-4 p-2.5 rounded bg-slate-50 border border-slate-200 flex flex-wrap items-center justify-between gap-2">
            <span className="text-xs font-medium text-slate-600">
              Mẫu điền nhanh kịch bản:
            </span>
            <div className="flex items-center gap-1.5">
              <button
                type="button"
                onClick={() => applyPreset('standard')}
                className="px-2.5 py-1 rounded text-xs font-semibold bg-white border border-slate-300 hover:bg-slate-100 text-[#0F172A] cursor-pointer"
              >
                Ca chuẩn (18:00 - 22:00)
              </button>
              <button
                type="button"
                onClick={() => applyPreset('overlap')}
                className="px-2.5 py-1 rounded text-xs font-semibold bg-amber-50 border border-amber-300 hover:bg-amber-100 text-amber-900 cursor-pointer"
                title="Dùng để tạo ca giao thoa khung giờ 19:00 - 23:00 nhằm test Compound Trigger ORA-20001"
              >
                Ca trùng giờ (19:00 - 23:00)
              </button>
            </div>
          </div>

          <form onSubmit={handleCreateShift} className="space-y-3.5">
            <div>
              <label className="block text-xs font-semibold text-slate-700 mb-1">
                Tiêu đề ca làm việc *
              </label>
              <input
                type="text"
                required
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                className="w-full px-3 py-2 rounded border border-slate-300 text-sm focus:outline-none focus:border-[#0F2942]"
                placeholder="VD: Barista ca tối cuối tuần"
              />
            </div>

            <div>
              <label className="block text-xs font-semibold text-slate-700 mb-1">
                Danh mục ngành nghề (CATEGORY) *
              </label>
              <select
                value={category}
                onChange={(e) => setCategory(e.target.value)}
                className="w-full px-3 py-2 rounded border border-slate-300 text-sm bg-white focus:outline-none focus:border-[#0F2942]"
              >
                {CATEGORIES.map((cat) => (
                  <option key={cat.value} value={cat.value}>
                    {cat.label}
                  </option>
                ))}
              </select>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-xs font-semibold text-slate-700 mb-1">
                  Thời gian bắt đầu *
                </label>
                <input
                  type="datetime-local"
                  required
                  value={startTime}
                  onChange={(e) => setStartTime(e.target.value)}
                  className="w-full px-2.5 py-2 rounded border border-slate-300 text-xs font-mono focus:outline-none focus:border-[#0F2942]"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-slate-700 mb-1">
                  Thời gian kết thúc *
                </label>
                <input
                  type="datetime-local"
                  required
                  value={endTime}
                  onChange={(e) => setEndTime(e.target.value)}
                  className="w-full px-2.5 py-2 rounded border border-slate-300 text-xs font-mono focus:outline-none focus:border-[#0F2942]"
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-xs font-semibold text-slate-700 mb-1">
                  Số lượng cần tuyển (Slot) *
                </label>
                <input
                  type="number"
                  min="1"
                  max="50"
                  required
                  value={slots}
                  onChange={(e) => setSlots(e.target.value)}
                  className="w-full px-3 py-2 rounded border border-slate-300 text-sm font-mono tabular-nums focus:outline-none focus:border-[#0F2942]"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-slate-700 mb-1">
                  Mức lương / giờ (VNĐ) *
                </label>
                <input
                  type="number"
                  min="10000"
                  step="1000"
                  required
                  value={hourlyRate}
                  onChange={(e) => setHourlyRate(e.target.value)}
                  className="w-full px-3 py-2 rounded border border-slate-300 text-sm font-mono tabular-nums focus:outline-none focus:border-[#0F2942]"
                />
              </div>
            </div>

            {/* Ô textarea description_text phục vụ sinh Vector 384 chiều */}
            <div>
              <div className="flex items-center justify-between mb-1">
                <label className="block text-xs font-semibold text-slate-700">
                  Mô tả chi tiết ca làm (description_text) *
                </label>
                <span className="inline-flex items-center gap-1 text-[11px] font-mono text-[#1E3A5F]">
                  <Sparkles className="w-3 h-3" />
                  Sinh Vector 384 chiều
                </span>
              </div>
              <textarea
                rows={3}
                required
                value={descriptionText}
                onChange={(e) => setDescriptionText(e.target.value)}
                className="w-full px-3 py-2 rounded border border-slate-300 text-xs leading-relaxed focus:outline-none focus:border-[#0F2942]"
                placeholder="Mô tả chi tiết công việc, kỹ năng yêu cầu để AI tạo Vector 384 chiều..."
              />
            </div>

            {/* Hộp tính nháp tiền ký quỹ Escrow */}
            <div className="p-3.5 rounded bg-[#F8FAFC] border border-slate-300 space-y-1.5">
              <div className="flex items-center justify-between text-xs">
                <span className="font-semibold text-slate-600 flex items-center gap-1.5">
                  <Lock className="w-3.5 h-3.5 text-[#0F2942]" />
                  Dự tính tiền ký quỹ Escrow bị khóa:
                </span>
                <span className="font-mono text-slate-600">
                  {slots} slot × {draftCalculation.hours}h × {formatVND(hourlyRate)}
                </span>
              </div>
              <div className="flex items-baseline justify-between pt-1 border-t border-slate-200">
                <span className="text-xs text-slate-500">
                  Trừ trực tiếp từ ví doanh nghiệp:
                </span>
                <span className="text-lg font-bold text-[#0F2942] font-mono tabular-nums">
                  {formatVND(draftCalculation.totalEscrow)}
                </span>
              </div>
              {selectedClient &&
                selectedClient.kyc_status !== 'VERIFIED' && (
                  <p className="text-[11px] text-amber-800 bg-amber-50 px-2 py-1 rounded border border-amber-200 mt-1">
                    Lưu ý: Quán đang ở trạng thái <strong>PENDING</strong>. Nếu bấm đăng ca ngay, Oracle Package sẽ chặn lỗi <strong>ORA-20011</strong> (hoặc duyệt KYC trước ở Tab 3).
                  </p>
                )}
            </div>

            <button
              type="submit"
              disabled={submittingShift || !draftCalculation.valid}
              className="w-full py-2.5 px-4 rounded bg-[#0F2942] hover:bg-[#1E3A5F] text-white text-sm font-semibold transition flex items-center justify-center gap-2 cursor-pointer disabled:opacity-50"
            >
              <Lock className="w-4 h-4" />
              <span>
                {submittingShift
                  ? 'Đang gọi PKG_SHIFT_OPERATIONS & Sinh Vector...'
                  : `Xác nhận Đăng ca & Khóa ${formatVND(
                      draftCalculation.totalEscrow
                    )}`}
              </span>
            </button>
          </form>
        </div>

        {/* Cột phải (7 cols): Danh sách Đơn sinh viên đã nhận ca & Báo bom ca */}
        <div className="lg:col-span-7 bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs flex flex-col justify-between">
          <div>
            <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
              <div className="flex items-center gap-2">
                <Users className="w-5 h-5 text-[#0F2942]" />
                <div>
                  <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                    Đơn sinh viên đã nhận ca (View V_SHIFT_BOOKING)
                  </h3>
                  <p className="text-xs text-slate-500">
                    Khi sinh viên vắng mặt, bấm &ldquo;Báo bom ca&rdquo; để trừ 20 điểm uy tín &amp; hoàn 100% tiền Escrow
                  </p>
                </div>
              </div>

              <label className="inline-flex items-center gap-1.5 text-xs font-medium text-slate-700 cursor-pointer">
                <input
                  type="checkbox"
                  checked={filterBySelectedClient}
                  onChange={(e) => setFilterBySelectedClient(e.target.checked)}
                  className="rounded border-slate-300"
                />
                <span>Chỉ hiện quán đang chọn</span>
              </label>
            </div>

            {displayedBookings.length === 0 ? (
              <div className="py-12 text-center text-sm text-slate-500 border border-dashed border-slate-200 rounded">
                Chưa có đơn nhận ca nào trong danh sách.
              </div>
            ) : (
              <div className="overflow-x-auto border border-[#E2E8F0] rounded">
                <table className="w-full text-xs text-left">
                  <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                    <tr>
                      <th className="py-2.5 px-3">Mã đơn</th>
                      <th className="py-2.5 px-3">Sinh viên nhận ca</th>
                      <th className="py-2.5 px-3">Ca làm &amp; Quán</th>
                      <th className="py-2.5 px-3">Khung giờ</th>
                      <th className="py-2.5 px-3">Trạng thái</th>
                      <th className="py-2.5 px-3 text-right">Thao tác nghiệp vụ</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-[#E2E8F0]">
                    {displayedBookings.map((b) => {
                      const canReportNoShow =
                        b.application_status === 'ACCEPTED' ||
                        b.application_status === 'APPLIED' ||
                        b.application_status === 'CHECKED_IN';

                      return (
                        <tr key={b.application_id} className="hover:bg-slate-50/80">
                          <td className="py-2.5 px-3 font-mono font-bold text-[#0F2942]">
                            #{b.application_id}
                          </td>
                          <td className="py-2.5 px-3">
                            <div className="font-semibold text-[#0F172A]">
                              {b.worker_name}
                            </div>
                            <div className="text-[11px] font-mono text-slate-500">
                              ID #{b.worker_id} • {b.worker_phone}
                            </div>
                          </td>
                          <td className="py-2.5 px-3">
                            <div className="font-semibold text-slate-900">
                              #{b.shift_id} — {b.shift_title}
                            </div>
                            <div className="text-[11px] text-slate-500">
                              {b.client_name} • {formatVND(b.hourly_rate)}/h
                            </div>
                          </td>
                          <td className="py-2.5 px-3 font-mono text-[11px] text-slate-700">
                            <div>BĐ: {formatDateTime(b.start_time)}</div>
                            <div>KT: {formatDateTime(b.end_time)}</div>
                          </td>
                          <td className="py-2.5 px-3">
                            <span
                              className={`inline-block font-mono text-[11px] font-bold px-2 py-0.5 rounded border ${
                                b.application_status === 'COMPLETED'
                                  ? 'bg-emerald-50 text-emerald-800 border-emerald-200'
                                  : b.application_status === 'NO_SHOW'
                                  ? 'bg-red-50 text-red-800 border-red-200'
                                  : 'bg-blue-50 text-blue-900 border-blue-200'
                              }`}
                            >
                              {b.application_status}
                            </span>
                          </td>
                          <td className="py-2.5 px-3 text-right">
                            {canReportNoShow ? (
                              <button
                                onClick={() => handleReportNoShow(b)}
                                disabled={reportingId === b.application_id}
                                className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded bg-red-600 hover:bg-red-700 text-white text-xs font-semibold transition cursor-pointer disabled:opacity-50"
                                title="Gọi PKG_SHIFT_OPERATIONS.REPORT_NO_SHOW_PENALTY"
                              >
                                <AlertTriangle className="w-3.5 h-3.5" />
                                <span>
                                  {reportingId === b.application_id
                                    ? 'Đang xử lý...'
                                    : 'Báo bom ca (No-Show)'}
                                </span>
                              </button>
                            ) : b.application_status === 'NO_SHOW' ? (
                              <span className="text-[11px] font-mono text-red-700 font-semibold">
                                Đã phạt -20đ &amp; Hoàn Escrow
                              </span>
                            ) : (
                              <span className="text-[11px] text-slate-400">
                                Đã hoàn tất
                              </span>
                            )}
                          </td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>
            )}
          </div>

          <div className="mt-4 pt-3 border-t border-slate-200 flex flex-wrap items-center justify-between text-[11px] font-mono text-slate-500">
            <span>Procedure: PKG_SHIFT_OPERATIONS.REPORT_NO_SHOW_PENALTY</span>
            <span>Tự động cập nhật WORKER_METADATA qua JSON_TRANSFORM</span>
          </div>
        </div>
      </div>

      {/* Khối 3: Bảng Sao kê Ví Ký quỹ Escrow (V_ESCROW_TRANSACTIONS) */}
      <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs">
        <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
          <div className="flex items-center gap-2">
            <FileText className="w-5 h-5 text-[#0F2942]" />
            <div>
              <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                Sao kê Giao dịch Ví &amp; Ký quỹ Escrow (View V_ESCROW_TRANSACTIONS)
              </h3>
              <p className="text-xs text-slate-500">
                Theo dõi trực tiếp các dòng khóa tiền (LOCK_ESCROW), hoàn tiền khi sinh viên bom ca (REFUND_ESCROW) và giải ngân (PAYOUT)
              </p>
            </div>
          </div>
          <span className="text-xs font-mono text-slate-500">
            Tổng số: {displayedEscrow.length} giao dịch
          </span>
        </div>

        <div className="overflow-x-auto border border-[#E2E8F0] rounded">
          <table className="w-full text-xs text-left">
            <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
              <tr>
                <th className="py-2.5 px-3">Mã GD</th>
                <th className="py-2.5 px-3">Loại giao dịch</th>
                <th className="py-2.5 px-3">Đối tượng</th>
                <th className="py-2.5 px-3 text-right">Số tiền</th>
                <th className="py-2.5 px-3 text-right">Số dư trước</th>
                <th className="py-2.5 px-3 text-right">Số dư sau</th>
                <th className="py-2.5 px-3">Nội dung chi tiết</th>
                <th className="py-2.5 px-3">Thời gian</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#E2E8F0]">
              {displayedEscrow.map((t) => {
                const isLock = t.txn_type === 'LOCK_ESCROW';
                const isRefund = t.txn_type === 'REFUND_ESCROW';
                const isPayout = t.txn_type === 'PAYOUT';

                return (
                  <tr key={t.txn_id} className="hover:bg-slate-50">
                    <td className="py-2.5 px-3 font-mono font-bold text-slate-800">
                      #{t.txn_id}
                    </td>
                    <td className="py-2.5 px-3">
                      <span
                        className={`inline-flex items-center gap-1 font-mono text-[11px] font-bold px-2 py-0.5 rounded border ${
                          isLock
                            ? 'bg-blue-50 text-blue-900 border-blue-200'
                            : isRefund
                            ? 'bg-emerald-50 text-emerald-800 border-emerald-200'
                            : isPayout
                            ? 'bg-slate-100 text-slate-800 border-slate-300'
                            : 'bg-amber-50 text-amber-800 border-amber-200'
                        }`}
                      >
                        {isLock ? (
                          <ArrowUpRight className="w-3 h-3 text-blue-700" />
                        ) : (
                          <ArrowDownLeft className="w-3 h-3 text-emerald-700" />
                        )}
                        {t.txn_type}
                      </span>
                    </td>
                    <td className="py-2.5 px-3">
                      <span className="font-mono text-[11px] text-slate-500 mr-1">
                        [{t.target_type}]
                      </span>
                      <strong className="text-slate-900">
                        {t.company_name || t.worker_name || 'Sàn ShiftConnect'}
                      </strong>
                    </td>
                    <td
                      className={`py-2.5 px-3 text-right font-mono font-bold tabular-nums ${
                        isLock
                          ? 'text-blue-800'
                          : isRefund
                          ? 'text-emerald-700'
                          : 'text-slate-900'
                      }`}
                    >
                      {isLock ? '-' : '+'}
                      {formatVND(t.amount)}
                    </td>
                    <td className="py-2.5 px-3 text-right font-mono tabular-nums text-slate-600">
                      {formatVND(t.balance_before)}
                    </td>
                    <td className="py-2.5 px-3 text-right font-mono font-bold tabular-nums text-slate-900">
                      {formatVND(t.balance_after)}
                    </td>
                    <td className="py-2.5 px-3 text-slate-700 max-w-xs">
                      {t.description}
                    </td>
                    <td className="py-2.5 px-3 font-mono text-[11px] text-slate-500 whitespace-nowrap">
                      <Clock className="w-3 h-3 inline mr-1" />
                      {formatDateTime(t.created_at)}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
