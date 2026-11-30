import React, { useState, useMemo } from 'react';
import {
  ShieldCheck,
  Building2,
  UserCheck,
  CheckCircle2,
  Clock,
  AlertOctagon,
  Filter,
} from 'lucide-react';
import { api, formatVND, formatDateTime } from '../api/client';

export default function AdminTab({
  staffList,
  selectedStaffId,
  setSelectedStaffId,
  clients,
  workers,
  incidents,
  onRefreshAll,
  onNotify,
}) {
  const selectedStaff = useMemo(
    () =>
      staffList.find((s) => Number(s.staff_id) === Number(selectedStaffId)) ||
      staffList[0] ||
      null,
    [staffList, selectedStaffId]
  );

  // Bộ lọc Tất cả / Chờ duyệt (PENDING) / Đã duyệt (VERIFIED)
  const [clientFilter, setClientFilter] = useState('ALL');
  const [workerFilter, setWorkerFilter] = useState('ALL');
  const [approvingKey, setApprovingKey] = useState(null);

  const filteredClients = useMemo(() => {
    if (clientFilter === 'ALL') return clients;
    return clients.filter((c) => c.kyc_status === clientFilter);
  }, [clients, clientFilter]);

  const filteredWorkers = useMemo(() => {
    if (workerFilter === 'ALL') return workers;
    return workers.filter((w) => w.kyc_status === workerFilter);
  }, [workers, workerFilter]);

  // Duyệt KYC Doanh nghiệp
  const handleApproveClient = async (client) => {
    if (!selectedStaff) return;
    const key = `client-${client.client_id}`;
    setApprovingKey(key);
    try {
      const res = await api.approveClientKyc({
        staff_id: Number(selectedStaff.staff_id),
        client_id: Number(client.client_id),
        note: `Nhân viên ${selectedStaff.full_name} xác thực giấy phép kinh doanh F&B`,
      });
      await onRefreshAll();
      onNotify({
        type: 'success',
        oraCode: 'PKG_ADMIN_KYC',
        title: 'Duyệt KYC Doanh nghiệp thành công',
        message: `${res.message} Doanh nghiệp "${client.company_name}" đã chuyển sang trạng thái VERIFIED.`,
        sourceObject: 'PKG_ADMIN_KYC.APPROVE_CLIENT_KYC',
      });
    } catch (err) {
      onNotify({
        type: 'error',
        oraCode: err.oraCode || 'ORA-20001',
        title: 'Lỗi khi duyệt KYC Doanh nghiệp',
        message: err.message,
        sourceObject: 'PKG_ADMIN_KYC.APPROVE_CLIENT_KYC',
      });
    } finally {
      setApprovingKey(null);
    }
  };

  // Duyệt KYC Sinh viên
  const handleApproveWorker = async (worker) => {
    if (!selectedStaff) return;
    const key = `worker-${worker.worker_id}`;
    setApprovingKey(key);
    try {
      const res = await api.approveWorkerKyc({
        staff_id: Number(selectedStaff.staff_id),
        worker_id: Number(worker.worker_id),
        note: `Nhân viên ${selectedStaff.full_name} đã đối chiếu CCCD và thẻ sinh viên`,
      });
      await onRefreshAll();
      onNotify({
        type: 'success',
        oraCode: 'PKG_ADMIN_KYC',
        title: 'Duyệt KYC Sinh viên thành công',
        message: `${res.message} Sinh viên "${worker.full_name}" đã chuyển sang trạng thái VERIFIED.`,
        sourceObject: 'PKG_ADMIN_KYC.APPROVE_WORKER_KYC',
      });
    } catch (err) {
      onNotify({
        type: 'error',
        oraCode: err.oraCode || 'ORA-20005',
        title: 'Lỗi khi duyệt KYC Sinh viên',
        message: err.message,
        sourceObject: 'PKG_ADMIN_KYC.APPROVE_WORKER_KYC',
      });
    } finally {
      setApprovingKey(null);
    }
  };

  const pendingClientsCount = clients.filter(
    (c) => c.kyc_status === 'PENDING'
  ).length;
  const pendingWorkersCount = workers.filter(
    (w) => w.kyc_status === 'PENDING'
  ).length;

  return (
    <div className="space-y-6">
      {/* Khối 1: Bộ chọn Nhân viên vận hành */}
      <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <div className="p-2.5 rounded bg-[#0F2942] text-white">
            <ShieldCheck className="w-5 h-5" />
          </div>
          <div>
            <h2 className="text-base font-bold text-[#0F172A]">
              Trung tâm Vận hành, Định danh KYC &amp; Xử lý Sự cố
            </h2>
            <p className="text-xs text-slate-500">
              Thực thi gói thủ tục <code className="font-mono">PKG_ADMIN_KYC</code> và giám sát nhật ký vi phạm <code className="font-mono">V_INCIDENT_REPORTS</code>
            </p>
          </div>
        </div>

        <div className="flex flex-col sm:flex-row sm:items-center gap-2">
          <label className="text-xs font-semibold text-slate-600 uppercase">
            Nhân viên trực vận hành:
          </label>
          <select
            value={selectedStaff?.staff_id || ''}
            onChange={(e) => setSelectedStaffId(Number(e.target.value))}
            className="px-3 py-2 rounded border border-slate-300 bg-white text-sm font-semibold text-[#0F172A] focus:outline-none focus:border-[#0F2942]"
          >
            {staffList.map((st) => (
              <option key={st.staff_id} value={st.staff_id}>
                #{st.staff_id} — {st.full_name} ({st.role} • {st.status})
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Khối 2: Hai bảng Duyệt KYC Doanh nghiệp & Sinh viên */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Bảng 1: Danh sách Doanh nghiệp F&B */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs flex flex-col justify-between">
          <div>
            <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
              <div className="flex items-center gap-2">
                <Building2 className="w-5 h-5 text-[#0F2942]" />
                <div>
                  <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                    Danh sách Doanh nghiệp F&amp;B ({clients.length})
                  </h3>
                  <p className="text-xs text-slate-500">
                    Chờ duyệt: <strong>{pendingClientsCount}</strong> hồ sơ
                  </p>
                </div>
              </div>

              {/* Bộ lọc Tất cả / Chờ duyệt / Đã duyệt */}
              <div className="flex items-center gap-1 text-xs">
                <Filter className="w-3.5 h-3.5 text-slate-400 mr-1" />
                {[
                  { id: 'ALL', label: 'Tất cả' },
                  { id: 'PENDING', label: `Chờ duyệt (${pendingClientsCount})` },
                  { id: 'VERIFIED', label: 'Đã duyệt' },
                ].map((f) => (
                  <button
                    key={f.id}
                    type="button"
                    onClick={() => setClientFilter(f.id)}
                    className={`px-2.5 py-1 rounded border transition cursor-pointer ${
                      clientFilter === f.id
                        ? 'bg-[#0F2942] text-white border-[#0F2942] font-semibold'
                        : 'bg-white text-slate-700 border-slate-300 hover:bg-slate-50'
                    }`}
                  >
                    {f.label}
                  </button>
                ))}
              </div>
            </div>

            <div className="overflow-x-auto border border-[#E2E8F0] rounded">
              <table className="w-full text-xs text-left">
                <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                  <tr>
                    <th className="py-2.5 px-3">ID</th>
                    <th className="py-2.5 px-3">Doanh nghiệp / Đại diện</th>
                    <th className="py-2.5 px-3 text-right">Số dư ví</th>
                    <th className="py-2.5 px-3">Trạng thái KYC</th>
                    <th className="py-2.5 px-3 text-right">Hành động</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[#E2E8F0]">
                  {filteredClients.map((c) => {
                    const isPending = c.kyc_status === 'PENDING';
                    const isVerified = c.kyc_status === 'VERIFIED';
                    const isBusy = approvingKey === `client-${c.client_id}`;

                    return (
                      <tr key={c.client_id} className="hover:bg-slate-50">
                        <td className="py-2.5 px-3 font-mono font-bold text-[#0F2942]">
                          #{c.client_id}
                        </td>
                        <td className="py-2.5 px-3">
                          <div className="font-bold text-[#0F172A]">
                            {c.company_name}
                          </div>
                          <div className="text-[11px] text-slate-500">
                            {c.contact_person} • {c.phone_number}
                          </div>
                        </td>
                        <td className="py-2.5 px-3 text-right font-mono tabular-nums font-semibold">
                          {formatVND(c.wallet_balance)}
                        </td>
                        <td className="py-2.5 px-3">
                          <span
                            className={`inline-flex items-center gap-1 font-mono text-[11px] font-bold px-2 py-0.5 rounded border ${
                              isVerified
                                ? 'bg-emerald-50 text-emerald-800 border-emerald-200'
                                : 'bg-amber-50 text-amber-800 border-amber-200'
                            }`}
                          >
                            {isVerified ? (
                              <CheckCircle2 className="w-3 h-3" />
                            ) : (
                              <Clock className="w-3 h-3" />
                            )}
                            {c.kyc_status}
                          </span>
                        </td>
                        <td className="py-2.5 px-3 text-right">
                          {isPending ? (
                            <button
                              type="button"
                              onClick={() => handleApproveClient(c)}
                              disabled={isBusy}
                              className="px-3 py-1.5 rounded bg-[#0F2942] hover:bg-[#1E3A5F] text-white text-xs font-semibold transition cursor-pointer disabled:opacity-50"
                            >
                              {isBusy ? 'Đang duyệt...' : 'Duyệt KYC'}
                            </button>
                          ) : (
                            <span className="inline-flex items-center gap-1 text-[11px] font-mono font-semibold text-emerald-700">
                              <CheckCircle2 className="w-3.5 h-3.5" />
                              Đã xác thực
                            </span>
                          )}
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </div>

          <div className="mt-3 pt-2.5 border-t border-slate-100 text-[11px] font-mono text-slate-500">
            Stored Procedure: PKG_ADMIN_KYC.APPROVE_CLIENT_KYC
          </div>
        </div>

        {/* Bảng 2: Danh sách Sinh viên ứng viên */}
        <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs flex flex-col justify-between">
          <div>
            <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
              <div className="flex items-center gap-2">
                <UserCheck className="w-5 h-5 text-[#0F2942]" />
                <div>
                  <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                    Danh sách Sinh viên Ứng viên ({workers.length})
                  </h3>
                  <p className="text-xs text-slate-500">
                    Chờ duyệt: <strong>{pendingWorkersCount}</strong> hồ sơ
                  </p>
                </div>
              </div>

              {/* Bộ lọc Tất cả / Chờ duyệt / Đã duyệt */}
              <div className="flex items-center gap-1 text-xs">
                <Filter className="w-3.5 h-3.5 text-slate-400 mr-1" />
                {[
                  { id: 'ALL', label: 'Tất cả' },
                  { id: 'PENDING', label: `Chờ duyệt (${pendingWorkersCount})` },
                  { id: 'VERIFIED', label: 'Đã duyệt' },
                ].map((f) => (
                  <button
                    key={f.id}
                    type="button"
                    onClick={() => setWorkerFilter(f.id)}
                    className={`px-2.5 py-1 rounded border transition cursor-pointer ${
                      workerFilter === f.id
                        ? 'bg-[#0F2942] text-white border-[#0F2942] font-semibold'
                        : 'bg-white text-slate-700 border-slate-300 hover:bg-slate-50'
                    }`}
                  >
                    {f.label}
                  </button>
                ))}
              </div>
            </div>

            <div className="overflow-x-auto border border-[#E2E8F0] rounded">
              <table className="w-full text-xs text-left">
                <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                  <tr>
                    <th className="py-2.5 px-3">ID</th>
                    <th className="py-2.5 px-3">Họ tên &amp; CCCD</th>
                    <th className="py-2.5 px-3 text-right">Uy tín</th>
                    <th className="py-2.5 px-3">Trạng thái KYC</th>
                    <th className="py-2.5 px-3 text-right">Hành động</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[#E2E8F0]">
                  {filteredWorkers.map((w) => {
                    const isPending = w.kyc_status === 'PENDING';
                    const isVerified = w.kyc_status === 'VERIFIED';
                    const isBusy = approvingKey === `worker-${w.worker_id}`;

                    return (
                      <tr key={w.worker_id} className="hover:bg-slate-50">
                        <td className="py-2.5 px-3 font-mono font-bold text-[#0F2942]">
                          #{w.worker_id}
                        </td>
                        <td className="py-2.5 px-3">
                          <div className="font-bold text-[#0F172A]">
                            {w.full_name}
                          </div>
                          <div className="text-[11px] font-mono text-slate-500">
                            CCCD: {w.citizen_id} • {w.phone_number}
                          </div>
                        </td>
                        <td className="py-2.5 px-3 text-right font-mono tabular-nums">
                          <span
                            className={`font-bold ${
                              w.reputation_score < 100
                                ? 'text-red-600'
                                : 'text-slate-900'
                            }`}
                          >
                            {w.reputation_score}/100
                          </span>
                          {w.no_show_count > 0 && (
                            <div className="text-[10px] text-red-600">
                              Bom ca: {w.no_show_count}
                            </div>
                          )}
                        </td>
                        <td className="py-2.5 px-3">
                          <span
                            className={`inline-flex items-center gap-1 font-mono text-[11px] font-bold px-2 py-0.5 rounded border ${
                              isVerified
                                ? 'bg-emerald-50 text-emerald-800 border-emerald-200'
                                : 'bg-amber-50 text-amber-800 border-amber-200'
                            }`}
                          >
                            {isVerified ? (
                              <CheckCircle2 className="w-3 h-3" />
                            ) : (
                              <Clock className="w-3 h-3" />
                            )}
                            {w.kyc_status}
                          </span>
                        </td>
                        <td className="py-2.5 px-3 text-right">
                          {isPending ? (
                            <button
                              type="button"
                              onClick={() => handleApproveWorker(w)}
                              disabled={isBusy}
                              className="px-3 py-1.5 rounded bg-[#0F2942] hover:bg-[#1E3A5F] text-white text-xs font-semibold transition cursor-pointer disabled:opacity-50"
                            >
                              {isBusy ? 'Đang duyệt...' : 'Duyệt KYC'}
                            </button>
                          ) : (
                            <span className="inline-flex items-center gap-1 text-[11px] font-mono font-semibold text-emerald-700">
                              <CheckCircle2 className="w-3.5 h-3.5" />
                              Đã xác thực
                            </span>
                          )}
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </div>

          <div className="mt-3 pt-2.5 border-t border-slate-100 text-[11px] font-mono text-slate-500">
            Stored Procedure: PKG_ADMIN_KYC.APPROVE_WORKER_KYC
          </div>
        </div>
      </div>

      {/* Khối 3: Bảng Nhật ký Sự cố & Xử phạt Bom ca (V_INCIDENT_REPORTS) */}
      <div className="bg-white rounded-md border border-[#E2E8F0] p-5 shadow-2xs">
        <div className="flex flex-wrap items-center justify-between gap-2 pb-3 mb-4 border-b border-[#E2E8F0]">
          <div className="flex items-center gap-2">
            <AlertOctagon className="w-5 h-5 text-red-700" />
            <div>
              <h3 className="text-sm sm:text-base font-bold text-[#0F172A]">
                Nhật ký Sự cố &amp; Chế tài Xử phạt Bom ca (View V_INCIDENT_REPORTS)
              </h3>
              <p className="text-xs text-slate-500">
                Ghi nhận tự động khi chủ quán báo bom ca qua PKG_SHIFT_OPERATIONS.REPORT_NO_SHOW_PENALTY
              </p>
            </div>
          </div>
          <span className="text-xs font-mono text-slate-500">
            Tổng số biên bản: {incidents.length}
          </span>
        </div>

        {incidents.length === 0 ? (
          <div className="py-10 text-center text-sm text-slate-500 border border-dashed border-slate-200 rounded">
            Chưa có sự cố hay vụ bom ca nào được ghi nhận.
          </div>
        ) : (
          <div className="overflow-x-auto border border-[#E2E8F0] rounded">
            <table className="w-full text-xs text-left">
              <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                <tr>
                  <th className="py-2.5 px-3">Mã BB</th>
                  <th className="py-2.5 px-3">Ca làm việc</th>
                  <th className="py-2.5 px-3">Loại vi phạm</th>
                  <th className="py-2.5 px-3">Đối tượng bị phạt</th>
                  <th className="py-2.5 px-3 text-right">Điểm trừ</th>
                  <th className="py-2.5 px-3">Nội dung biên bản</th>
                  <th className="py-2.5 px-3">Trạng thái</th>
                  <th className="py-2.5 px-3">Thời gian</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#E2E8F0]">
                {incidents.map((inc) => (
                  <tr key={inc.report_id} className="hover:bg-slate-50">
                    <td className="py-2.5 px-3 font-mono font-bold text-[#0F2942]">
                      #{inc.report_id}
                    </td>
                    <td className="py-2.5 px-3 font-semibold text-slate-900">
                      #{inc.shift_id} — {inc.shift_title}
                    </td>
                    <td className="py-2.5 px-3">
                      <span className="font-mono text-[11px] font-bold px-2 py-0.5 rounded bg-red-50 text-red-800 border border-red-200">
                        {inc.incident_type}
                      </span>
                    </td>
                    <td className="py-2.5 px-3 font-mono">
                      Sinh viên ID #{inc.target_id}
                    </td>
                    <td className="py-2.5 px-3 text-right font-mono font-bold text-red-700 tabular-nums">
                      -{inc.penalty_points} điểm
                    </td>
                    <td className="py-2.5 px-3 text-slate-700 max-w-md">
                      {inc.description}
                    </td>
                    <td className="py-2.5 px-3">
                      <span className="font-mono text-[11px] font-bold px-2 py-0.5 rounded bg-emerald-50 text-emerald-800 border border-emerald-200">
                        {inc.status}
                      </span>
                    </td>
                    <td className="py-2.5 px-3 font-mono text-[11px] text-slate-500 whitespace-nowrap">
                      {formatDateTime(inc.created_at)}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
