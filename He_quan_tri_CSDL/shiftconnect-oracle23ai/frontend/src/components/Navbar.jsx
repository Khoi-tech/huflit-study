import React from 'react';
import {
  Building2,
  UserCheck,
  ShieldCheck,
  BarChart3,
  Database,
  RefreshCw,
} from 'lucide-react';

const TABS = [
  {
    id: 'client',
    label: '1. Doanh nghiệp (F&B & Escrow)',
    shortLabel: 'Doanh nghiệp',
    icon: Building2,
    desc: 'PKG_SHIFT_OPERATIONS • Khóa & Hoàn ký quỹ',
  },
  {
    id: 'worker',
    label: '2. Sinh viên (AI Vector & Nhận ca)',
    shortLabel: 'Sinh viên & AI',
    icon: UserCheck,
    desc: 'VECTOR_DISTANCE • Compound Trigger ORA-20001',
  },
  {
    id: 'admin',
    label: '3. Vận hành & KYC (Admin An)',
    shortLabel: 'Vận hành & KYC',
    icon: ShieldCheck,
    desc: 'PKG_ADMIN_KYC • Duyệt hồ sơ & Xử phạt',
  },
  {
    id: 'analytics',
    label: '4. Thống kê & Property Graph',
    shortLabel: 'Thống kê & Graph',
    icon: BarChart3,
    desc: 'Window Functions • JSON_TABLE • GRAPH_TABLE',
  },
];

export default function Navbar({
  activeTab,
  setActiveTab,
  onRefreshAll,
  isRefreshing,
  dbConnected,
}) {
  return (
    <header className="bg-[#0F2942] text-white border-b border-[#1E3A5F] sticky top-0 z-30">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* Top Row: Brand & Oracle 23ai Status */}
        <div className="flex flex-wrap items-center justify-between py-3.5 gap-3 border-b border-[#1E3A5F]/80">
          <div className="flex items-center gap-3">
            <div className="w-9 h-9 rounded bg-white text-[#0F2942] flex items-center justify-center font-bold text-lg tracking-tight shadow-sm">
              SC
            </div>
            <div>
              <div className="flex items-center gap-2.5">
                <h1 className="font-bold text-base sm:text-lg tracking-tight text-white">
                  ShiftConnect Enterprise
                </h1>
                <span className="text-[11px] font-mono uppercase px-2 py-0.5 rounded bg-[#1E3A5F] text-slate-200 border border-slate-600/60">
                  Oracle Database 23ai
                </span>
              </div>
              <p className="text-xs text-slate-300">
                Nền tảng kết nối nhân sự thời vụ F&amp;B / Sự kiện — Kiến trúc PL/SQL Packages, AI Vector &amp; Property Graph
              </p>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <div className="hidden md:flex items-center gap-2 px-3 py-1.5 rounded bg-[#1E3A5F]/70 border border-slate-600/50 text-xs">
              <Database className="w-3.5 h-3.5 text-emerald-400" />
              <span className="font-mono text-slate-200">GIGWORK@FREEPDB1</span>
              <span
                className={`w-2 h-2 rounded-full ${
                  dbConnected ? 'bg-emerald-400' : 'bg-amber-400'
                }`}
                title={dbConnected ? 'Đã kết nối Oracle 23ai' : 'Đang kiểm tra kết nối'}
              />
            </div>

            <button
              onClick={onRefreshAll}
              disabled={isRefreshing}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded bg-[#1E3A5F] hover:bg-slate-700 text-xs font-medium text-white border border-slate-500/40 transition cursor-pointer disabled:opacity-60"
              title="Đồng bộ lại toàn bộ dữ liệu từ Oracle 23ai"
            >
              <RefreshCw
                className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`}
              />
              <span>Đồng bộ DB</span>
            </button>
          </div>
        </div>

        {/* Bottom Row: 4 Navigation Tabs */}
        <nav className="grid grid-cols-2 lg:grid-cols-4 gap-1 pt-2">
          {TABS.map((tab) => {
            const Icon = tab.icon;
            const isActive = activeTab === tab.id;
            return (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id)}
                className={`group flex items-center gap-2.5 px-3.5 py-2.5 text-left border-b-2 transition-colors cursor-pointer ${
                  isActive
                    ? 'border-white bg-[#1E3A5F]/90 text-white font-semibold'
                    : 'border-transparent text-slate-300 hover:text-white hover:bg-[#1E3A5F]/40 font-medium'
                }`}
              >
                <Icon
                  className={`w-4 h-4 shrink-0 ${
                    isActive ? 'text-white' : 'text-slate-400 group-hover:text-slate-200'
                  }`}
                />
                <div className="min-w-0">
                  <div className="text-xs sm:text-sm leading-tight truncate">{tab.label}</div>
                  <div className="text-[10px] font-mono text-slate-300/80 hidden xl:block mt-0.5 truncate">
                    {tab.desc}
                  </div>
                </div>
              </button>
            );
          })}
        </nav>
      </div>
    </header>
  );
}
