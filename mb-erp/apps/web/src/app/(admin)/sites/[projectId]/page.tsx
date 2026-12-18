'use client';

import React, { useState } from 'react';
import { useParams } from 'next/navigation';
import Link from 'next/link';
import { INITIAL_APPROVALS, INITIAL_FLAGS, SITES, WORKERS } from '@/lib/mock-data';
import { KpiTile, MoneyText, StatusChip } from '@/components/ui/primitives';
import { ArrowLeft } from 'lucide-react';

const TABS = [
  'Overview',
  'Timeline',
  'Attendance',
  'Allowance',
  'Estimates',
  'Expenses',
  'Ledger',
  'Materials',
  'Bills',
  'Flags',
  'History',
] as const;

type TabName = (typeof TABS)[number];

export default function SiteDetailPage() {
  const params = useParams<{ projectId: string }>();
  const site = SITES.find((s) => s.id === params.projectId) ?? SITES[0];
  const [activeTab, setActiveTab] = useState<TabName>('Overview');

  const siteFlags = INITIAL_FLAGS.filter((f) => f.siteCode === site.code);
  const siteExpenses = INITIAL_APPROVALS.filter((a) => a.siteCode === site.code);
  const siteWorkers = WORKERS.filter((w) => w.primarySite === site.code);
  const profitSoFar = site.contractValuePaise - site.spentPaise;
  const allowanceRemaining = site.allowanceBudgetPaise - site.allowanceDrawnPaise;

  return (
    <div className="space-y-5">
      <div>
        <Link href="/sites" className="inline-flex items-center gap-1 text-xs font-semibold text-orange-600 hover:underline">
          <ArrowLeft className="h-3.5 w-3.5" /> Back to all sites
        </Link>
        <div className="mt-2 flex flex-wrap items-center justify-between gap-3">
          <div>
            <h1 className="text-2xl font-bold text-slate-900">
              {site.code} — {site.name}
            </h1>
            <p className="text-sm text-slate-500">
              {site.district} · {site.operator} · {site.towerType} · Supervisor: {site.supervisor}
            </p>
          </div>
          <StatusChip status={site.status} />
        </div>
      </div>

      {/* 11-Tab Navigation */}
      <div className="flex gap-1 overflow-x-auto rounded-xl border border-slate-200 bg-white p-1.5">
        {TABS.map((tab) => (
          <button
            key={tab}
            type="button"
            onClick={() => setActiveTab(tab)}
            className={`shrink-0 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
              activeTab === tab ? 'bg-[#EA580C] text-white' : 'text-slate-600 hover:bg-slate-100'
            }`}
          >
            {tab}
          </button>
        ))}
      </div>

      {/* Tab Content */}
      {activeTab === 'Overview' && (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <KpiTile label="Contract Value" value={<MoneyText paise={site.contractValuePaise} />} />
          <KpiTile label="Total Spent" value={<MoneyText paise={site.spentPaise} />} />
          <KpiTile label="Operator Paid" value={<MoneyText paise={site.paidPaise} />} />
          <KpiTile
            label="Projected Margin"
            value={<MoneyText paise={profitSoFar} />}
            tone={profitSoFar >= 0 ? 'success' : 'danger'}
          />
        </div>
      )}

      {activeTab === 'Timeline' && (
        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <h2 className="mb-4 text-base font-semibold text-slate-900">Stage Timeline (Planned vs Actual)</h2>
          <div className="space-y-3">
            {site.stages.length === 0 ? (
              <p className="text-sm text-slate-500">No construction stages for this place type.</p>
            ) : (
              site.stages.map((st) => (
                <div key={st.name} className="flex items-center justify-between rounded-lg border border-slate-100 bg-slate-50 p-3 text-sm">
                  <div>
                    <p className="font-semibold text-slate-900">{st.name}</p>
                    <p className="text-xs text-slate-500">
                      Planned: {st.plannedDays}d · Actual: {st.actualDays}d
                    </p>
                  </div>
                  <StatusChip status={st.status} />
                </div>
              ))
            )}
          </div>
        </div>
      )}

      {activeTab === 'Attendance' && (
        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-base font-semibold text-slate-900">Assigned Workers ({siteWorkers.length})</h2>
            <Link href="/attendance" className="text-xs font-semibold text-orange-600 hover:underline">
              Open full monthly grid
            </Link>
          </div>
          <div className="divide-y divide-slate-100 text-sm">
            {siteWorkers.map((w) => (
              <div key={w.id} className="flex items-center justify-between py-2.5">
                <div>
                  <p className="font-medium text-slate-900">{w.name}</p>
                  <p className="text-xs text-slate-500">{w.contractor}</p>
                </div>
                <div className="text-right">
                  <p className="font-semibold">{w.daysThisMonth} days</p>
                  <p className="text-xs text-slate-500">
                    <MoneyText paise={w.dayRatePaise} />/day
                  </p>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {activeTab === 'Allowance' && (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          <KpiTile label="Day-0 Allowance Budget" value={<MoneyText paise={site.allowanceBudgetPaise} />} />
          <KpiTile label="Drawn to Date" value={<MoneyText paise={site.allowanceDrawnPaise} />} />
          <KpiTile
            label={allowanceRemaining >= 0 ? 'Remaining / Saved' : 'Overrun'}
            value={<MoneyText paise={Math.abs(allowanceRemaining)} />}
            tone={allowanceRemaining >= 0 ? 'success' : 'danger'}
          />
        </div>
      )}

      {(activeTab === 'Estimates' || activeTab === 'Expenses') && (
        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <h2 className="mb-3 text-base font-semibold text-slate-900">{activeTab} for {site.code}</h2>
          <div className="divide-y divide-slate-100 text-sm">
            {siteExpenses.map((e) => (
              <div key={e.id} className="flex items-center justify-between py-3">
                <div>
                  <p className="font-semibold text-slate-900">{e.description}</p>
                  <p className="text-xs text-slate-500">
                    {e.category} · {e.requester}
                  </p>
                </div>
                <div className="flex items-center gap-3">
                  <MoneyText paise={e.amountPaise} className="font-semibold" />
                  <StatusChip status={e.status} />
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {activeTab === 'Flags' && (
        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <h2 className="mb-3 text-base font-semibold text-slate-900">Site Red Flags ({siteFlags.length})</h2>
          <div className="space-y-3">
            {siteFlags.map((f) => (
              <div key={f.id} className="rounded-lg border border-slate-200 p-3 text-sm">
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-900">{f.rule}</span>
                  <StatusChip status={f.status} />
                </div>
                <p className="mt-1 text-xs text-slate-600">{f.evidence}</p>
              </div>
            ))}
          </div>
        </div>
      )}

      {['Ledger', 'Materials', 'Bills', 'History'].includes(activeTab) && (
        <div className="rounded-xl border border-slate-200 bg-white p-6 text-sm text-slate-600">
          <h2 className="mb-2 text-base font-semibold text-slate-900">{activeTab}</h2>
          <p>
            {activeTab === 'Materials'
              ? 'Phase 2/3 POs, delivery challans, and BOQ consumption comparison will appear here.'
              : `Live ${activeTab.toLowerCase()} records for ${site.code} (${site.name}) are synced from the central API ledger.`}
          </p>
        </div>
      )}
    </div>
  );
}
