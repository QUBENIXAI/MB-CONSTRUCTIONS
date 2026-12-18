'use client';

import React, { useState } from 'react';
import { SUPERVISOR_CASH, SupervisorCash } from '@/lib/mock-data';
import { DateIST, KpiTile, MoneyText } from '@/components/ui/primitives';
import { PlusCircle } from 'lucide-react';

export default function CashPage() {
  const [supervisors, setSupervisors] = useState<SupervisorCash[]>(SUPERVISOR_CASH);
  const [selectedSupId, setSelectedSupId] = useState(SUPERVISOR_CASH[0].id);
  const [amountRupees, setAmountRupees] = useState('10000');
  const [mode, setMode] = useState<'ADVANCE' | 'SETTLEMENT'>('ADVANCE');

  const netCash = supervisors.reduce((acc, s) => acc + s.balancePaise, 0);

  function handleRecord(e: React.FormEvent) {
    e.preventDefault();
    const paise = Math.round(Number(amountRupees || 0) * 100);
    if (paise <= 0) return;
    setSupervisors((prev) =>
      prev.map((s) =>
        s.id === selectedSupId
          ? {
              ...s,
              balancePaise: mode === 'ADVANCE' ? s.balancePaise + paise : s.balancePaise - paise,
              totalAdvancesPaise: mode === 'ADVANCE' ? s.totalAdvancesPaise + paise : s.totalAdvancesPaise,
              lastActivityIso: new Date().toISOString(),
            }
          : s,
      ),
    );
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Supervisor Cash & Advances</h1>
        <p className="text-sm text-slate-500">Insert-only supervisor cash ledger · Advances minus approved expenses</p>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
        <KpiTile label="Net Cash with Supervisors" value={<MoneyText paise={netCash} />} />
        <KpiTile
          label="Total Advances Issued"
          value={<MoneyText paise={supervisors.reduce((a, s) => a + s.totalAdvancesPaise, 0)} />}
        />
        <KpiTile
          label="Approved Spend"
          value={<MoneyText paise={supervisors.reduce((a, s) => a + s.totalApprovedSpendPaise, 0)} />}
        />
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm lg:col-span-2">
          <h2 className="mb-4 text-base font-semibold text-slate-900">Supervisor Balances</h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead>
                <tr className="border-b border-slate-200 text-xs uppercase text-slate-500">
                  <th className="py-2 pr-3">Supervisor</th>
                  <th className="py-2 pr-3">Sites</th>
                  <th className="py-2 pr-3 text-right">Advances</th>
                  <th className="py-2 pr-3 text-right">Approved Spend</th>
                  <th className="py-2 pr-3 text-right">Net Balance</th>
                  <th className="py-2">Last Activity</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {supervisors.map((s) => (
                  <tr key={s.id}>
                    <td className="py-3 pr-3 font-semibold text-slate-900">{s.name}</td>
                    <td className="py-3 pr-3 text-xs text-slate-600">{s.assignedSites.join(', ')}</td>
                    <td className="py-3 pr-3 text-right"><MoneyText paise={s.totalAdvancesPaise} /></td>
                    <td className="py-3 pr-3 text-right"><MoneyText paise={s.totalApprovedSpendPaise} /></td>
                    <td className={`py-3 pr-3 text-right font-bold ${s.balancePaise < 0 ? 'text-rose-700' : 'text-emerald-700'}`}>
                      <MoneyText paise={s.balancePaise} />
                    </td>
                    <td className="py-3 text-xs text-slate-500"><DateIST iso={s.lastActivityIso} includeTime /></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        <form onSubmit={handleRecord} className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
          <h2 className="mb-4 flex items-center gap-2 text-base font-semibold text-slate-900">
            <PlusCircle className="h-4 w-4 text-orange-600" />
            Record Advance / Settlement
          </h2>
          <div className="space-y-3 text-sm">
            <div>
              <label className="block text-xs font-medium text-slate-600">Entry Type</label>
              <select
                value={mode}
                onChange={(e) => setMode(e.target.value as 'ADVANCE' | 'SETTLEMENT')}
                className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2"
              >
                <option value="ADVANCE">Issue Advance</option>
                <option value="SETTLEMENT">Record Settlement / Return</option>
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600">Supervisor</label>
              <select
                value={selectedSupId}
                onChange={(e) => setSelectedSupId(e.target.value)}
                className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2"
              >
                {supervisors.map((s) => (
                  <option key={s.id} value={s.id}>{s.name}</option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600">Amount (₹)</label>
              <input
                type="number"
                min={1}
                value={amountRupees}
                onChange={(e) => setAmountRupees(e.target.value)}
                className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2"
              />
            </div>
            <button
              type="submit"
              className="w-full rounded-lg bg-[#EA580C] px-4 py-2 font-semibold text-white hover:bg-[#C2410C]"
            >
              Post Ledger Entry
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
