'use client';

import React, { useState } from 'react';
import { WORKERS } from '@/lib/mock-data';
import { MoneyText } from '@/components/ui/primitives';

export default function WorkersPage() {
  const [query, setQuery] = useState('');
  const filtered = WORKERS.filter(
    (w) =>
      w.name.toLowerCase().includes(query.toLowerCase()) ||
      w.contractor.toLowerCase().includes(query.toLowerCase()) ||
      w.primarySite.toLowerCase().includes(query.toLowerCase()),
  );

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Workers Directory</h1>
          <p className="text-sm text-slate-500">Daily-wage labour and office staff · Face enrolment & rate cards</p>
        </div>
        <input
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search worker, contractor, site..."
          className="w-64 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-sm"
        />
      </div>

      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white shadow-sm">
        <table className="w-full text-left text-sm">
          <thead>
            <tr className="border-b border-slate-200 bg-slate-50 text-xs uppercase text-slate-500">
              <th className="px-4 py-3">Name</th>
              <th className="px-4 py-3">Type</th>
              <th className="px-4 py-3">Contractor</th>
              <th className="px-4 py-3">Primary Site</th>
              <th className="px-4 py-3">Face ID</th>
              <th className="px-4 py-3 text-right">Day Rate</th>
              <th className="px-4 py-3 text-right">Days (Month)</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filtered.map((w) => (
              <tr key={w.id} className="hover:bg-slate-50">
                <td className="px-4 py-3 font-semibold text-slate-900">{w.name}</td>
                <td className="px-4 py-3 text-xs text-slate-600">{w.type.replace('_', ' ')}</td>
                <td className="px-4 py-3 text-slate-700">{w.contractor}</td>
                <td className="px-4 py-3 font-mono text-xs text-slate-700">{w.primarySite}</td>
                <td className="px-4 py-3">
                  <span
                    className={`rounded-full px-2 py-0.5 text-xs font-medium ${
                      w.faceEnrolled ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-800'
                    }`}
                  >
                    {w.faceEnrolled ? 'Enrolled' : 'Pending'}
                  </span>
                </td>
                <td className="px-4 py-3 text-right"><MoneyText paise={w.dayRatePaise} /></td>
                <td className="px-4 py-3 text-right font-semibold">{w.daysThisMonth}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
