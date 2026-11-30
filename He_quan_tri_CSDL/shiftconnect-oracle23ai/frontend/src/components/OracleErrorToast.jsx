import React from 'react';
import { AlertOctagon, CheckCircle2, X, ShieldAlert, Terminal } from 'lucide-react';

/**
 * Hiển thị phản hồi từ Oracle Database 23ai.
 * QUY TẮC BẮT BUỘC: Khi gặp lỗi ORA-20xxx (ví dụ ORA-20001 từ Compound Trigger),
 * thông báo KHÔNG tự động ẩn mà giữ nguyên trên màn hình cho đến khi bấm nút X
 * để phục vụ demo trực tiếp và chụp hình báo cáo đồ án.
 */
export default function OracleErrorToast({ notification, onClose }) {
  if (!notification) return null;

  const isError = notification.type === 'error';
  const oraCode = notification.oraCode || (isError ? 'ORA-20001' : 'ORACLE-OK');
  const isOverlapTrigger =
    oraCode === 'ORA-20001' ||
    String(notification.message || '').includes('trùng khung giờ');

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-4">
      <div
        role="alert"
        className={`rounded-md border p-4 shadow-sm transition-all ${
          isError
            ? 'bg-[#FEF2F2] border-red-300 text-[#0F172A]'
            : 'bg-[#ECFDF5] border-emerald-300 text-[#0F172A]'
        }`}
      >
        <div className="flex items-start justify-between gap-4">
          <div className="flex items-start gap-3">
            {isError ? (
              <div className="p-2 rounded bg-red-600 text-white shrink-0 mt-0.5">
                <AlertOctagon className="w-5 h-5" />
              </div>
            ) : (
              <div className="p-2 rounded bg-emerald-700 text-white shrink-0 mt-0.5">
                <CheckCircle2 className="w-5 h-5" />
              </div>
            )}

            <div className="space-y-1">
              <div className="flex flex-wrap items-center gap-2">
                <span
                  className={`inline-flex items-center gap-1 px-2 py-0.5 rounded text-xs font-mono font-bold uppercase ${
                    isError
                      ? 'bg-red-700 text-white'
                      : 'bg-emerald-800 text-white'
                  }`}
                >
                  <Terminal className="w-3 h-3" />
                  {oraCode}
                </span>

                <span className="text-xs font-semibold uppercase tracking-wider text-slate-700">
                  {notification.title ||
                    (isError
                      ? 'Phản hồi ngoại lệ từ Oracle Database 23ai'
                      : 'Giao dịch Oracle Database 23ai hoàn tất')}
                </span>

                {isError && (
                  <span className="text-[11px] font-mono text-red-700 bg-red-100 px-2 py-0.5 rounded border border-red-200">
                    Giữ cố định để chụp báo cáo (Bấm X để đóng)
                  </span>
                )}
              </div>

              <p
                className={`text-sm sm:text-base font-semibold ${
                  isError ? 'text-red-900' : 'text-emerald-950'
                }`}
              >
                {notification.message}
              </p>

              {notification.sourceObject && (
                <div className="text-xs font-mono text-slate-600 flex flex-wrap items-center gap-x-4 gap-y-1 pt-0.5">
                  <span>
                    Đối tượng DB: <strong>{notification.sourceObject}</strong>
                  </span>
                  {isOverlapTrigger && (
                    <span className="inline-flex items-center gap-1 text-red-800 font-semibold">
                      <ShieldAlert className="w-3.5 h-3.5" />
                      Đã chặn Mutating Table (ORA-04091) bằng Compound Trigger 3 pha
                    </span>
                  )}
                </div>
              )}
            </div>
          </div>

          <button
            onClick={onClose}
            className={`p-1.5 rounded hover:bg-black/5 transition cursor-pointer shrink-0 ${
              isError ? 'text-red-800' : 'text-emerald-800'
            }`}
            title="Đóng thông báo"
          >
            <X className="w-5 h-5" />
          </button>
        </div>
      </div>
    </div>
  );
}
