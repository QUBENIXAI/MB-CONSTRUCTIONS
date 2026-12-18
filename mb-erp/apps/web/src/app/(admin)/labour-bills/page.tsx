'use client';

import React, { useState } from 'react';
import { CONTRACTORS } from '@/lib/mock-data';
import { MoneyText, StatusChip } from '@/components/ui/primitives';
import { FilePlus2 } from 'lucide-react';

export default function LabourBillsPage() {
  const [contractorId, setContractorId] = useState(CONTRACTORS[0].id);
  const [period, setPeriod] = useState('16–30 Nov 2026');
  const [claimedRupees, setClaimedRupees] = useState('84240');
  const [generated, setGenerated] = useState(false);

  const selected = CONTRACTORS.find((c) => c.id === contractorId) ?? CONTRACTORS[0];
  const systemComputedPaise = selected.workPayablePaise;
  const claimedPaise = Math.round(Number(claimedRupees || 0) * 100);
  const variancePaise = claimedPaise - systemComputedPaise;

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Labour Bills</h1>
        <p className="text-sm text-slate-500">Auto-generated from face-matched attendance · Compare contractor claim vs verified days</p>
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
          <h2 className="mb-4 flex items-center gap-2 text-base font-semibold text-slate-900">
            <FilePlus2 className="h-4 w-4 text-orange-600" />
            Generate Labour Bill
          </h2>
          <div className="space-y-3 text-sm">
            <div>
              <label className="block text-xs font-medium text-slate-600">Contractor</label>
              <select
                value={contractorId}
                onChange={(e) => setContractorId(e.target.value)}
                className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2"
              >
                {CONTRACTORS.map((c) => (
                  <option key={c.id} value={c.id}>{c.name}</option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600">Period</label>
              <input
                type="text"
                value={period}
                onChange={(e) => setPeriod(e.target.value)}
                className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600">Contractor Claimed Amount (₹)</label>
              <input
                type="number"
                value={claimedRupees}
                onChange={(e) => setClaimedRupees(e.target.value)}
                className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2"
              />
            </div>
            <button
              type="button"
              onClick={() => setGenerated(true)}
              className="w-full rounded-lg bg-[#EA580C] px-4 py-2 font-semibold text-white hover:bg-[#C2410C]"
            >
              Preview & Save Draft
            </button>
          </div>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm lg:col-span-2">
          <div className="flex items-center justify-between border-b border-slate-100 pb-3">
            <div>
              <h2 className="text-base font-semibold text-slate-900">Bill Verification — {selected.name}</h2>
              <p className="text-xs text-slate-500">Period: {period}</p>
            </div>
            <StatusChip status={generated ? 'SUBMITTED' : selected.lastBillStatus} />
          </div>

          <div className="mt-4 grid grid-cols-1 gap-4 sm:grid-cols-3">
            <div className="rounded-lg bg-slate-50 p-3">
              <p className="text-xs text-slate-500">Attendance-Verified</p>
              <p className="mt-1 text-lg font-bold text-slate-900"><MoneyText paise={systemComputedPaise} /></p>
            </div>
            <div className="rounded-lg bg-slate-50 p-3">
              <p className="text-xs text-slate-500">Contractor Claimed</p>
              <p className="mt-1 text-lg font-bold text-slate-900"><MoneyText paise={claimedPaise} /></p>
            </div>
            <div className={`rounded-lg p-3 ${variancePaise > 0 ? 'bg-rose-50' : 'bg-emerald-50'}`}>
              <p className="text-xs text-slate-600">Variance</p>
              <p className={`mt-1 text-lg font-bold ${variancePaise > 0 ? 'text-rose-700' : 'text-emerald-700'}`}>
                <MoneyText paise={variancePaise} />
              </p>
            </div>
          </div>

          {variancePaise > 0 && (
            <p className="mt-4 rounded-lg border border-rose-200 bg-rose-50 p-3 text-xs text-rose-800">
              Red Flag: Claimed amount exceeds face-matched attendance total. Submitting this bill routes it to the Owner with an automatic `CLAIMED_ABOVE_ATTENDANCE` flag.
            </p>
          )}
        </div>
      </div>
    </div>
  );
}
