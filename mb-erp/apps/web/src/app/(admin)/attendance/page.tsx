'use client';

import React, { useMemo, useState } from 'react';
import { WORKERS } from '@/lib/mock-data';
import { MoneyText } from '@/components/ui/primitives';
import { Download } from 'lucide-react';

function getDaysInMonth(monthStr: string): number[] {
  const [yearStr, monthNumStr] = monthStr.split('-');
  const year = Number(yearStr) || 2026;
  const monthNum = Number(monthNumStr) || 11;
  const totalDays = new Date(year, monthNum, 0).getDate();
  return Array.from({ length: totalDays }, (_, i) => i + 1);
}

function getCellCode(workerIdx: number, day: number): { code: string; tone: string; manual?: boolean } {
  const mod = (workerIdx * 7 + day) % 11;
  if (mod === 0) return { code: 'ABS', tone: 'bg-amber-100 text-amber-900' };
  if (mod === 4) return { code: 'NW', tone: 'bg-slate-200 text-slate-700' };
  if (workerIdx >= 5 && mod % 2 === 0) return { code: 'OFC', tone: 'bg-sky-100 text-sky-900' };
  const siteCode = workerIdx % 2 === 0 ? 'KH14' : 'CT19';
  return { code: siteCode, tone: 'bg-emerald-50 text-emerald-900', manual: mod === 3 };
}

export default function AttendanceGridPage() {
  const [month, setMonth] = useState('2026-11');
  const [workerType, setWorkerType] = useState<'LABOUR' | 'OFFICE_STAFF'>('LABOUR');

  const days = useMemo(() => getDaysInMonth(month), [month]);

  const filteredWorkers = useMemo(
    () => WORKERS.filter((w) => w.type === workerType),
    [workerType],
  );

  const dailyPresentTotals = useMemo(() => {
    return days.map((d) =>
      filteredWorkers.reduce((acc, _w, idx) => {
        const cell = getCellCode(idx, d);
        return acc + (cell.code !== 'ABS' && cell.code !== 'NW' ? 1 : 0);
      }, 0),
    );
  }, [days, filteredWorkers]);

  function exportCsv() {
    const header = ['Worker', 'Contractor', ...days.map((d) => `Day ${d}`), 'Present Days', 'Rate (INR)', 'Total Pay (INR)'];
    const rows = filteredWorkers.map((w, idx) => {
      const cells = days.map((d) => getCellCode(idx, d).code);
      const present = cells.filter((c) => c !== 'ABS' && c !== 'NW').length;
      const rate = Math.round(w.dayRatePaise / 100);
      return [w.name, w.contractor, ...cells, String(present), String(rate), String(present * rate)];
    });
    const csv = [header, ...rows].map((r) => r.join(',')).join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `mb-attendance-${workerType.toLowerCase()}-${month}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  }

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Monthly Attendance Grid</h1>
          <p className="text-sm text-slate-500">
            Excel-compatible layout ({days.length} days) · Scroll horizontally to view full month
          </p>
        </div>
        <button
          type="button"
          onClick={exportCsv}
          className="inline-flex items-center gap-2 rounded-lg bg-[#EA580C] px-3.5 py-2 text-sm font-semibold text-white hover:bg-[#C2410C]"
        >
          <Download className="h-4 w-4" />
          Export Sheet (CSV/Excel)
        </button>
      </div>

      <div className="flex flex-wrap items-center gap-3 rounded-xl border border-slate-200 bg-white p-3">
        <input
          type="month"
          value={month}
          onChange={(e) => setMonth(e.target.value)}
          className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
        />
        <div className="flex gap-1 rounded-lg border border-slate-200 p-0.5">
          {(['LABOUR', 'OFFICE_STAFF'] as const).map((t) => (
            <button
              key={t}
              type="button"
              onClick={() => setWorkerType(t)}
              className={`rounded-md px-3 py-1 text-xs font-semibold ${
                workerType === t ? 'bg-[#EA580C] text-white' : 'text-slate-600'
              }`}
            >
              {t === 'LABOUR' ? 'Labour' : 'Office Staff'}
            </button>
          ))}
        </div>
        <div className="ml-auto flex flex-wrap gap-3 text-xs text-slate-600">
          <span className="inline-flex items-center gap-1"><span className="h-3 w-3 rounded border border-emerald-300 bg-emerald-100" /> Present</span>
          <span className="inline-flex items-center gap-1"><span className="h-3 w-3 rounded border border-amber-300 bg-amber-100" /> Absent</span>
          <span className="inline-flex items-center gap-1"><span className="h-3 w-3 rounded bg-slate-200" /> No Work</span>
          <span className="inline-flex items-center gap-1"><span className="h-3 w-3 rounded bg-sky-100" /> Office</span>
        </div>
      </div>

      <div className="overflow-x-scroll rounded-xl border border-slate-200 bg-white shadow-sm">
        <table className="min-w-max border-collapse text-xs">
          <thead>
            <tr className="border-b border-slate-200 bg-slate-50 text-slate-600">
              <th className="sticky left-0 z-10 border-r border-slate-200 bg-slate-50 px-3 py-2.5 text-left font-semibold">
                Worker
              </th>
              <th className="px-3 py-2.5 text-left font-semibold">Contractor</th>
              {days.map((d) => (
                <th key={d} className="min-w-[44px] px-1.5 py-2.5 text-center font-semibold">
                  {d}
                </th>
              ))}
              <th className="border-l border-slate-200 px-3 py-2.5 text-right font-semibold">Days</th>
              <th className="px-3 py-2.5 text-right font-semibold">Rate</th>
              <th className="px-3 py-2.5 text-right font-semibold">Total Pay</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filteredWorkers.map((worker, wIdx) => {
              const cells = days.map((d) => getCellCode(wIdx, d));
              const presentDays = cells.filter((c) => c.code !== 'ABS' && c.code !== 'NW').length;
              const wagePaise = presentDays * worker.dayRatePaise;
              return (
                <tr key={worker.id} className="hover:bg-slate-50">
                  <td className="sticky left-0 z-10 border-r border-slate-200 bg-white px-3 py-2 font-semibold text-slate-900">
                    {worker.name}
                  </td>
                  <td className="px-3 py-2 text-slate-600">{worker.contractor}</td>
                  {cells.map((cell, i) => (
                    <td key={i} className="p-1 text-center">
                      <span className={`relative inline-block rounded px-1.5 py-1 font-mono text-[10px] font-semibold ${cell.tone}`}>
                        {cell.code}
                        {cell.manual && (
                          <span className="absolute -right-0.5 -top-0.5 h-1.5 w-1.5 rounded-full bg-rose-600" title="Manual override" />
                        )}
                      </span>
                    </td>
                  ))}
                  <td className="border-l border-slate-200 px-3 py-2 text-right font-semibold text-slate-900">{presentDays}</td>
                  <td className="px-3 py-2 text-right text-slate-600">
                    <MoneyText paise={worker.dayRatePaise} />
                  </td>
                  <td className="px-3 py-2 text-right font-bold text-slate-900">
                    <MoneyText paise={wagePaise} />
                  </td>
                </tr>
              );
            })}
          </tbody>
          <tfoot>
            <tr className="border-t border-slate-200 bg-slate-50 font-semibold text-slate-700">
              <td className="sticky left-0 z-10 border-r border-slate-200 bg-slate-50 px-3 py-2">Present / Day</td>
              <td className="px-3 py-2 text-slate-400">—</td>
              {dailyPresentTotals.map((total, idx) => (
                <td key={idx} className="px-1.5 py-2 text-center text-[11px] text-[#EA580C]">
                  {total}
                </td>
              ))}
              <td colSpan={3} className="border-l border-slate-200 px-3 py-2 text-right text-xs text-slate-500">
                Full Month ({days.length} days)
              </td>
            </tr>
          </tfoot>
        </table>
      </div>
    </div>
  );
}
