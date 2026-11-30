import React from 'react';

export default function StatCard({
  label,
  value,
  subtext,
  icon: Icon,
  badge,
  badgeColor = 'slate',
  valueClassName = '',
}) {
  const badgeStyles = {
    emerald: 'bg-emerald-50 text-emerald-800 border-emerald-200',
    amber: 'bg-amber-50 text-amber-800 border-amber-200',
    red: 'bg-red-50 text-red-800 border-red-200',
    navy: 'bg-slate-100 text-[#0F2942] border-slate-300',
    slate: 'bg-slate-100 text-slate-700 border-slate-200',
  };

  return (
    <div className="bg-white rounded-md border border-[#E2E8F0] p-4 shadow-2xs flex flex-col justify-between">
      <div className="flex items-center justify-between gap-2 mb-2">
        <span className="text-xs font-semibold uppercase tracking-wider text-slate-500">
          {label}
        </span>
        <div className="flex items-center gap-2">
          {badge && (
            <span
              className={`text-[11px] font-mono font-semibold px-2 py-0.5 rounded border ${
                badgeStyles[badgeColor] || badgeStyles.slate
              }`}
            >
              {badge}
            </span>
          )}
          {Icon && (
            <div className="p-1.5 rounded bg-slate-100 text-[#1E3A5F]">
              <Icon className="w-4 h-4" />
            </div>
          )}
        </div>
      </div>

      <div>
        <div
          className={`text-xl sm:text-2xl font-bold tracking-tight text-[#0F172A] tabular-nums ${valueClassName}`}
        >
          {value}
        </div>
        {subtext && (
          <p className="text-xs text-slate-500 mt-1 leading-relaxed">{subtext}</p>
        )}
      </div>
    </div>
  );
}
