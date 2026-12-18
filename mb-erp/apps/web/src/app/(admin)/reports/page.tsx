'use client';

import React, { useState } from 'react';
import { Download, FileSpreadsheet } from 'lucide-react';

const REPORT_TYPES = [
  { id: 'wage_sheet', name: 'Monthly Wage Sheet (Excel Layout)', desc: 'Worker-day grid with contractor totals and rate × days' },
  { id: 'supervisor_ledger', name: 'Supervisor Cash Ledger', desc: 'Advances, approved expenses, and net balances' },
  { id: 'site_pnl', name: 'Site-wise P&L Summary', desc: 'Contract value, category spend, and margin per tower' },
  { id: 'flags_audit', name: 'Red Flags & Money Held Back', desc: 'Open and resolved anomalies with Owner notes' },
];

export default function ReportsPage() {
  const [recent, setRecent] = useState<{ id: string; name: string; generatedAt: string }[]>([
    { id: 'rep_1', name: 'Monthly Wage Sheet (Nov 2026).xlsx', generatedAt: 'Today, 09:45 AM IST' },
  ]);

  function triggerExport(name: string) {
    setRecent((prev) => [
      { id: `rep_${Date.now()}`, name: `${name}.xlsx`, generatedAt: 'Just now' },
      ...prev,
    ]);
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Reports & Exports</h1>
        <p className="text-sm text-slate-500">Generate downloadable Excel and PDF statements</p>
      </div>

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        {REPORT_TYPES.map((r) => (
          <div key={r.id} className="flex items-start justify-between gap-4 rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
            <div>
              <h2 className="text-sm font-semibold text-slate-900">{r.name}</h2>
              <p className="mt-1 text-xs text-slate-500">{r.desc}</p>
            </div>
            <button
              type="button"
              onClick={() => triggerExport(r.name)}
              className="inline-flex shrink-0 items-center gap-1.5 rounded-lg bg-[#EA580C] px-3 py-1.5 text-xs font-semibold text-white hover:bg-[#C2410C]"
            >
              <Download className="h-3.5 w-3.5" />
              Export
            </button>
          </div>
        ))}
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
        <h2 className="mb-3 text-base font-semibold text-slate-900">Recent Exports</h2>
        <div className="divide-y divide-slate-100 text-sm">
          {recent.map((item) => (
            <div key={item.id} className="flex items-center justify-between py-2.5">
              <span className="inline-flex items-center gap-2 font-medium text-slate-800">
                <FileSpreadsheet className="h-4 w-4 text-orange-600" />
                {item.name}
              </span>
              <span className="text-xs text-slate-500">{item.generatedAt}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
