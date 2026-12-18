'use client';

import React, { useState } from 'react';
import { INITIAL_FLAGS, RedFlagItem } from '@/lib/mock-data';
import { FlagChip, KpiTile, MoneyText, StatusChip } from '@/components/ui/primitives';

export default function FlagsPage() {
  const [flags, setFlags] = useState<RedFlagItem[]>(INITIAL_FLAGS);

  const openFlags = flags.filter((f) => f.status === 'OPEN');
  const heldBackPaise = openFlags.reduce((acc, f) => acc + f.amountAtRiskPaise, 0);

  function resolveFlag(id: string, status: 'ACCEPTED' | 'REJECTED') {
    setFlags((prev) => prev.map((f) => (f.id === id ? { ...f, status } : f)));
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Red Flags & Controls</h1>
        <p className="text-sm text-slate-500">Automated bill, attendance, and allowance anomaly checks</p>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
        <KpiTile label="Open Flags" value={openFlags.length} tone="danger" />
        <KpiTile label="Money Held Back" value={<MoneyText paise={heldBackPaise} />} tone="warning" />
        <KpiTile label="Resolved This Month" value={flags.length - openFlags.length} tone="success" />
      </div>

      <div className="space-y-3">
        {flags.map((f) => (
          <div key={f.id} className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <div className="flex flex-wrap items-center gap-2">
                  <FlagChip severity={f.severity} label={f.rule} />
                  <span className="text-xs font-semibold text-slate-500">
                    {f.siteCode} · {f.siteName}
                  </span>
                </div>
                <p className="mt-2 text-sm font-semibold text-slate-900">{f.entityRef}</p>
                <p className="mt-1 text-xs text-slate-600">{f.evidence}</p>
              </div>

              <div className="text-right">
                <p className="text-sm font-bold text-rose-700">
                  <MoneyText paise={f.amountAtRiskPaise} /> at risk
                </p>
                <div className="mt-1"><StatusChip status={f.status} /></div>
              </div>
            </div>

            {f.status === 'OPEN' && (
              <div className="mt-4 flex flex-wrap gap-2 border-t border-slate-100 pt-3">
                <button
                  type="button"
                  onClick={() => resolveFlag(f.id, 'ACCEPTED')}
                  className="rounded-lg border border-orange-500 px-3 py-1.5 text-xs font-semibold text-orange-600 hover:bg-orange-50"
                >
                  Accept (Pay Anyway)
                </button>
                <button
                  type="button"
                  onClick={() => resolveFlag(f.id, 'REJECTED')}
                  className="rounded-lg border border-rose-300 bg-rose-50 px-3 py-1.5 text-xs font-semibold text-rose-700 hover:bg-rose-100"
                >
                  Reject (Do Not Pay)
                </button>
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}
