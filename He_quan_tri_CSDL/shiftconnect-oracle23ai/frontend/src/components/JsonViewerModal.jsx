import React from 'react';
import { X, FileJson, GraduationCap, AlertTriangle, Calendar } from 'lucide-react';
import { formatVND, formatDateTime } from '../api/client';

export default function JsonViewerModal({
  isOpen,
  onClose,
  title,
  entityName,
  metadataRecord,
  loading,
}) {
  if (!isOpen) return null;

  const meta = metadataRecord?.metadata || {};
  const summary = meta.summary || {};
  const monthlyHistory = Array.isArray(meta.monthly_history) ? meta.monthly_history : [];
  const incidentHistory = Array.isArray(meta.incident_history) ? meta.incident_history : [];
  const skills = Array.isArray(meta.skills) ? meta.skills : [];
  const districts = Array.isArray(meta.preferred_districts) ? meta.preferred_districts : [];

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/60 p-4 overflow-y-auto">
      <div className="bg-white border border-[#E2E8F0] rounded-md max-w-3xl w-full overflow-hidden shadow-xl">
        {/* Modal Header */}
        <div className="bg-[#0F2942] text-white px-5 py-3.5 flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <FileJson className="w-5 h-5 text-slate-200" />
            <div>
              <h3 className="text-sm sm:text-base font-bold">
                {title || 'Dữ liệu Cột JSON Bản địa (Oracle Database 23ai)'}
              </h3>
              <p className="text-xs text-slate-300 font-mono">
                Đối tượng: {entityName} • Bảng: WORKER_METADATA (Kiểu JSON Native)
              </p>
            </div>
          </div>
          <button
            onClick={onClose}
            className="p-1 rounded hover:bg-[#1E3A5F] text-slate-200 cursor-pointer"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Modal Content */}
        <div className="p-5 space-y-5 max-h-[80vh] overflow-y-auto">
          {loading ? (
            <div className="py-12 text-center text-sm text-slate-500">
              Đang đọc cột JSON native từ Oracle Database 23ai...
            </div>
          ) : !metadataRecord ? (
            <div className="py-8 text-center text-sm text-slate-500">
              Không tìm thấy bản ghi JSON Metadata cho đối tượng này.
            </div>
          ) : (
            <>
              {/* Thông tin học vấn & Kỹ năng */}
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="p-3.5 rounded bg-[#F8FAFC] border border-[#E2E8F0]">
                  <div className="flex items-center gap-2 text-xs font-bold uppercase text-[#1E3A5F] mb-2">
                    <GraduationCap className="w-4 h-4" />
                    <span>Thông tin Trường ĐH &amp; Kỹ năng</span>
                  </div>
                  <div className="space-y-1.5 text-xs">
                    <div>
                      <span className="text-slate-500">Trường:</span>{' '}
                      <strong className="text-slate-900">{meta.university || '—'}</strong>
                    </div>
                    <div>
                      <span className="text-slate-500">Chuyên ngành:</span>{' '}
                      <strong className="text-slate-900">
                        {meta.major || '—'} (Năm {meta.student_year || '—'})
                      </strong>
                    </div>
                    <div className="pt-1">
                      <span className="text-slate-500 block mb-1">Kỹ năng:</span>
                      <div className="flex flex-wrap gap-1">
                        {skills.map((sk, idx) => (
                          <span
                            key={idx}
                            className="px-2 py-0.5 rounded bg-white border border-slate-300 text-[#0F172A] font-medium"
                          >
                            {sk}
                          </span>
                        ))}
                      </div>
                    </div>
                    {districts.length > 0 && (
                      <div className="pt-1">
                        <span className="text-slate-500">Khu vực ưu tiên:</span>{' '}
                        <span className="font-medium text-slate-800">
                          {districts.join(', ')}
                        </span>
                      </div>
                    )}
                  </div>
                </div>

                {/* Trường tổng hợp $.summary */}
                <div className="p-3.5 rounded bg-[#F8FAFC] border border-[#E2E8F0]">
                  <div className="text-xs font-bold uppercase text-[#1E3A5F] mb-2">
                    Trường tổng hợp ($.summary)
                  </div>
                  <div className="grid grid-cols-3 gap-2 text-center pt-1">
                    <div className="bg-white p-2.5 rounded border border-slate-200">
                      <div className="text-[11px] text-slate-500">Tổng thu nhập</div>
                      <div className="text-xs sm:text-sm font-bold text-[#0F172A] font-mono tabular-nums mt-1">
                        {formatVND(summary.total_earnings || 0)}
                      </div>
                    </div>
                    <div className="bg-white p-2.5 rounded border border-slate-200">
                      <div className="text-[11px] text-slate-500">Số ca hoàn tất</div>
                      <div className="text-sm font-bold text-[#0F172A] font-mono tabular-nums mt-1">
                        {summary.shifts_completed ?? 0} ca
                      </div>
                    </div>
                    <div className="bg-white p-2.5 rounded border border-slate-200">
                      <div className="text-[11px] text-slate-500">Tổng bom ca</div>
                      <div
                        className={`text-sm font-bold font-mono tabular-nums mt-1 ${
                          (summary.no_show_total || 0) > 0 ? 'text-red-600' : 'text-emerald-700'
                        }`}
                      >
                        {summary.no_show_total ?? 0} lần
                      </div>
                    </div>
                  </div>
                  <div className="text-[11px] font-mono text-slate-500 mt-3">
                    Cập nhật lần cuối: {formatDateTime(metadataRecord.updated_at)}
                  </div>
                </div>
              </div>

              {/* Lịch sử sự cố (được thêm tự động bởi JSON_TRANSFORM khi báo bom ca) */}
              {incidentHistory.length > 0 && (
                <div className="p-3.5 rounded bg-red-50/70 border border-red-200">
                  <div className="flex items-center gap-2 text-xs font-bold uppercase text-red-800 mb-2">
                    <AlertTriangle className="w-4 h-4" />
                    <span>
                      Lịch sử vi phạm ghi bởi JSON_TRANSFORM ($.incident_history)
                    </span>
                  </div>
                  <div className="space-y-1.5">
                    {incidentHistory.map((inc, idx) => (
                      <div
                        key={idx}
                        className="text-xs bg-white px-3 py-2 rounded border border-red-200 flex flex-wrap items-center justify-between gap-2 font-mono"
                      >
                        <span>
                          Ca làm: <strong>#{inc.shift_id}</strong> • Loại:{' '}
                          <strong className="text-red-700">{inc.incident_type}</strong>
                        </span>
                        <span className="text-red-700 font-bold">
                          -{inc.penalty_points} điểm uy tín
                        </span>
                        <span className="text-slate-500">{inc.reported_at}</span>
                      </div>
                    ))}
                  </div>
                </div>
              )}

              {/* Bảng lịch sử theo tháng ($.monthly_history) */}
              {monthlyHistory.length > 0 && (
                <div>
                  <div className="flex items-center gap-1.5 text-xs font-bold uppercase text-slate-700 mb-2">
                    <Calendar className="w-3.5 h-3.5 text-[#1E3A5F]" />
                    <span>Mảng lịch sử theo tháng ($.monthly_history[*])</span>
                  </div>
                  <div className="overflow-x-auto border border-[#E2E8F0] rounded">
                    <table className="w-full text-xs text-left">
                      <thead className="bg-slate-100 text-slate-700 font-semibold border-b border-[#E2E8F0]">
                        <tr>
                          <th className="py-2 px-3">Tháng</th>
                          <th className="py-2 px-3 text-right">Số ca</th>
                          <th className="py-2 px-3 text-right">Thu nhập</th>
                          <th className="py-2 px-3 text-right">Số lần bom ca</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-[#E2E8F0]">
                        {monthlyHistory.map((m, i) => (
                          <tr key={i} className="hover:bg-slate-50">
                            <td className="py-2 px-3 font-mono font-semibold">{m.month}</td>
                            <td className="py-2 px-3 text-right font-mono tabular-nums">
                              {m.shifts_count}
                            </td>
                            <td className="py-2 px-3 text-right font-mono tabular-nums font-medium">
                              {formatVND(m.earnings)}
                            </td>
                            <td className="py-2 px-3 text-right font-mono tabular-nums">
                              {m.no_show_count}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}

              {/* Raw JSON Document */}
              <div>
                <div className="text-xs font-bold uppercase text-slate-600 mb-1.5">
                  Raw Oracle 23ai Native JSON Document
                </div>
                <pre className="bg-[#0F172A] text-slate-100 p-3.5 rounded text-xs font-mono overflow-x-auto leading-relaxed">
                  {JSON.stringify(meta, null, 2)}
                </pre>
              </div>
            </>
          )}
        </div>

        {/* Modal Footer */}
        <div className="bg-slate-50 px-5 py-3 border-t border-[#E2E8F0] flex justify-end">
          <button
            onClick={onClose}
            className="px-4 py-1.5 rounded bg-[#0F2942] hover:bg-[#1E3A5F] text-white text-xs font-semibold cursor-pointer"
          >
            Đóng cửa sổ
          </button>
        </div>
      </div>
    </div>
  );
}
