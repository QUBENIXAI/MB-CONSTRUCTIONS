'use client';

import React, { useMemo, useState } from 'react';
import Link from 'next/link';
import { INITIAL_FLAGS, SITES } from '@/lib/mock-data';
import { KpiTile, MoneyText, StatusChip } from '@/components/ui/primitives';
import { IndianRupee, TrendingUp, Wallet, Receipt, Filter, ShieldAlert } from 'lucide-react';

const CATEGORY_BREAKDOWN = [
  { label: 'Labour & Contractors', amountPaise: 94200000, pct: 46, color: 'bg-[#EA580C]' },
  { label: 'Fixed Materials (Steel)', amountPaise: 49000000, pct: 24, color: 'bg-amber-500' },
  { label: 'Variable Materials (Cement/Sand/Chips)', amountPaise: 32600000, pct: 16, color: 'bg-sky-500' },
  { label: 'Food, Water & Transport Allowances', amountPaise: 18500000, pct: 9, color: 'bg-emerald-500' },
  { label: 'Tools, Other & Non-Work (Separated)', amountPaise: 10000000, pct: 5, color: 'bg-slate-400' },
];

export default function AnalysisPage() {
  const [operatorFilter, setOperatorFilter] = useState('ALL');
  const [districtFilter, setDistrictFilter] = useState('ALL');

  const towerSites = useMemo(() => {
    return SITES.filter((s) => {
      if (s.placeType !== 'TOWER_SITE') return false;
      if (operatorFilter !== 'ALL' && s.operator !== operatorFilter) return false;
      if (districtFilter !== 'ALL' && s.district !== districtFilter) return false;
      return true;
    });
  }, [operatorFilter, districtFilter]);

  const totalContract = towerSites.reduce((a, s) => a + s.contractValuePaise, 0);
  const totalSpent = towerSites.reduce((a, s) => a + s.spentPaise, 0);
  const totalPaid = towerSites.reduce((a, s) => a + s.paidPaise, 0);
  const grossMargin = totalContract - totalSpent;
  const marginPct = totalContract > 0 ? Math.round((grossMargin / totalContract) * 100) : 0;
  const heldBackPaise = INITIAL_FLAGS.filter((f) => f.status === 'OPEN').reduce(
    (a, f) => a + f.amountAtRiskPaise,
    0,
  );

  return (
    <div className="space-y-6">
      {/* Header + Filters */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900">Financial Analysis & P&L</h1>
          <p className="mt-0.5 text-sm text-slate-500">
            Contract vs spent vs paid per tower site, category breakdown, and margin outliers
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <div className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-medium text-slate-700 shadow-xs">
            <Filter className="h-3.5 w-3.5 text-slate-400" />
            <select
              value={operatorFilter}
              onChange={(e) => setOperatorFilter(e.target.value)}
              className="bg-transparent font-semibold focus:outline-none"
            >
              <option value="ALL">Operator: All</option>
              <option value="Airtel">Airtel</option>
              <option value="Jio">Jio</option>
            </select>
          </div>

          <div className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-medium text-slate-700 shadow-xs">
            <select
              value={districtFilter}
              onChange={(e) => setDistrictFilter(e.target.value)}
              className="bg-transparent font-semibold focus:outline-none"
            >
              <option value="ALL">District: All</option>
              <option value="Khordha">Khordha</option>
              <option value="Cuttack">Cuttack</option>
              <option value="Puri">Puri</option>
              <option value="Jajpur">Jajpur</option>
            </select>
          </div>
        </div>
      </div>

      {/* 4 KPI Tiles */}
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KpiTile
          label="Total Contract Value"
          value={<MoneyText paise={totalContract} />}
          subtext={`${towerSites.length} tower projects`}
          tone="default"
          icon={<IndianRupee className="h-5 w-5" />}
        />
        <KpiTile
          label="Total Cost Spent"
          value={<MoneyText paise={totalSpent} />}
          subtext={`${totalContract > 0 ? Math.round((totalSpent / totalContract) * 100) : 0}% of contract`}
          tone="warning"
          icon={<Wallet className="h-5 w-5" />}
        />
        <KpiTile
          label="Operator Receipts Paid"
          value={<MoneyText paise={totalPaid} />}
          subtext="Collected from Airtel / Jio"
          tone="purple"
          icon={<Receipt className="h-5 w-5" />}
        />
        <KpiTile
          label="Gross Margin to Date"
          value={<MoneyText paise={grossMargin} />}
          trend={`${marginPct}%`}
          trendUp={grossMargin >= 0}
          subtext="projected margin"
          tone="success"
          icon={<TrendingUp className="h-5 w-5" />}
        />
      </div>

      {/* Contract vs Spend vs Paid + Category Breakdown */}
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <div className="rounded-2xl border border-slate-200/90 bg-white p-5 shadow-xs lg:col-span-2">
          <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
            <div>
              <h2 className="text-base font-bold text-slate-900">Per-Site Contract vs Spend vs Paid</h2>
              <p className="text-xs text-slate-500">Compare execution cost against operator billing</p>
            </div>
            <div className="flex items-center gap-4 text-xs font-medium text-slate-600">
              <span className="inline-flex items-center gap-1.5">
                <span className="h-2.5 w-2.5 rounded-xs bg-[#EA580C]" /> Cost Spent
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span className="h-2.5 w-2.5 rounded-xs bg-sky-500" /> Operator Paid
              </span>
            </div>
          </div>

          <div className="space-y-5">
            {towerSites.map((s) => {
              const spentPct =
                s.contractValuePaise > 0
                  ? Math.min(100, Math.round((s.spentPaise / s.contractValuePaise) * 100))
                  : 0;
              const paidPct =
                s.contractValuePaise > 0
                  ? Math.min(100, Math.round((s.paidPaise / s.contractValuePaise) * 100))
                  : 0;
              const siteMargin = s.contractValuePaise - s.spentPaise;
              return (
                <div key={s.id} className="rounded-xl border border-slate-100 bg-slate-50/50 p-3.5">
                  <div className="flex flex-wrap items-center justify-between gap-2 text-xs">
                    <div className="flex items-center gap-2">
                      <Link href={`/sites/${s.id}`} className="font-bold text-[#EA580C] hover:underline">
                        {s.code}
                      </Link>
                      <span className="font-semibold text-slate-800">{s.name}</span>
                      <span className="rounded bg-slate-200/70 px-1.5 py-0.5 text-[10px] font-semibold text-slate-600">
                        {s.operator}
                      </span>
                    </div>
                    <div className="text-slate-600">
                      Spent <MoneyText paise={s.spentPaise} className="font-semibold text-slate-900" /> ({spentPct}%)
                      {' · '}
                      Contract <MoneyText paise={s.contractValuePaise} className="font-semibold text-slate-900" />
                    </div>
                  </div>

                  <div className="mt-2.5 space-y-1.5">
                    <div className="h-2.5 w-full overflow-hidden rounded-full bg-slate-200/70">
                      <div className="h-full rounded-full bg-[#EA580C]" style={{ width: `${spentPct}%` }} />
                    </div>
                    <div className="h-2 w-full overflow-hidden rounded-full bg-slate-200/70">
                      <div className="h-full rounded-full bg-sky-500" style={{ width: `${paidPct}%` }} />
                    </div>
                  </div>

                  <div className="mt-2 flex items-center justify-between text-[11px] text-slate-500">
                    <span>Paid: <MoneyText paise={s.paidPaise} /> ({paidPct}%)</span>
                    <span className="font-semibold text-emerald-700">
                      Margin: <MoneyText paise={siteMargin} />
                    </span>
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        {/* Spend by Category + Money Held Back */}
        <div className="space-y-6">
          <div className="rounded-2xl border border-slate-200/90 bg-white p-5 shadow-xs">
            <h2 className="mb-4 text-base font-bold text-slate-900">Spend by Category</h2>
            <div className="space-y-3.5">
              {CATEGORY_BREAKDOWN.map((cat) => (
                <div key={cat.label}>
                  <div className="flex justify-between text-xs">
                    <span className="font-medium text-slate-700">{cat.label}</span>
                    <span className="font-semibold text-slate-900">
                      <MoneyText paise={cat.amountPaise} /> ({cat.pct}%)
                    </span>
                  </div>
                  <div className="mt-1.5 h-2 w-full overflow-hidden rounded-full bg-slate-100">
                    <div className={`h-full rounded-full ${cat.color}`} style={{ width: `${cat.pct}%` }} />
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-2xl border border-rose-200 bg-rose-50/60 p-5 shadow-xs">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2 text-rose-800">
                <ShieldAlert className="h-5 w-5" />
                <h3 className="text-sm font-bold">Money Held Back by Red Flags</h3>
              </div>
            </div>
            <p className="mt-2 text-2xl font-bold text-rose-700">
              <MoneyText paise={heldBackPaise} />
            </p>
            <p className="mt-1 text-xs text-rose-700/90">
              Prevented from payout due to over-estimate bills, attendance mismatches, and allowance overruns.
            </p>
            <Link
              href="/flags"
              className="mt-3 inline-block text-xs font-bold text-rose-800 underline hover:text-rose-900"
            >
              Inspect flagged items →
            </Link>
          </div>
        </div>
      </div>

      {/* Site P&L Summary Table */}
      <div className="rounded-2xl border border-slate-200/90 bg-white shadow-xs">
        <div className="px-5 py-4">
          <h2 className="text-base font-bold text-slate-900">Site P&L & Outlier Table</h2>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead>
              <tr className="border-y border-slate-200/80 bg-slate-50/90 text-xs font-semibold text-slate-600">
                <th className="px-5 py-3">Site</th>
                <th className="px-4 py-3">District</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3 text-right">Contract</th>
                <th className="px-4 py-3 text-right">Spent</th>
                <th className="px-4 py-3 text-right">Paid</th>
                <th className="px-5 py-3 text-right">Margin</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {towerSites.map((s) => {
                const margin = s.contractValuePaise - s.spentPaise;
                const pct = s.contractValuePaise > 0 ? Math.round((margin / s.contractValuePaise) * 100) : 0;
                return (
                  <tr key={s.id} className="hover:bg-slate-50/70">
                    <td className="px-5 py-3">
                      <Link href={`/sites/${s.id}`} className="font-semibold text-[#EA580C] hover:underline">
                        {s.code}
                      </Link>
                      <p className="text-xs text-slate-500">{s.name}</p>
                    </td>
                    <td className="px-4 py-3 text-slate-700">{s.district}</td>
                    <td className="px-4 py-3"><StatusChip status={s.status} /></td>
                    <td className="px-4 py-3 text-right"><MoneyText paise={s.contractValuePaise} /></td>
                    <td className="px-4 py-3 text-right"><MoneyText paise={s.spentPaise} /></td>
                    <td className="px-4 py-3 text-right"><MoneyText paise={s.paidPaise} /></td>
                    <td className="px-5 py-3 text-right font-bold text-emerald-700">
                      <MoneyText paise={margin} /> <span className="text-xs font-medium">({pct}%)</span>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
