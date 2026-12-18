'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import {
  INITIAL_APPROVALS,
  INITIAL_FLAGS,
  SITES,
  SUPERVISOR_CASH,
  SiteProject,
} from '@/lib/mock-data';
import { KpiTile, MoneyText, StatusChip, DateIST } from '@/components/ui/primitives';
import {
  MapPin,
  AlertCircle,
  ArrowRight,
  Users,
  RadioTower,
  IndianRupee,
  Clock,
  ShieldAlert,
  Filter,
  Download,
  List,
  MoreVertical,
  Calendar,
  Receipt,
  Camera,
} from 'lucide-react';

const STATUS_DOT: Record<string, string> = {
  SURVEY: 'bg-indigo-500 ring-4 ring-indigo-500/20',
  IN_PROGRESS: 'bg-emerald-500 ring-4 ring-emerald-500/20',
  DELAYED: 'bg-amber-500 ring-4 ring-amber-500/20',
  COMPLETED: 'bg-slate-400 ring-4 ring-slate-400/20',
};

function projectPinPosition(lat: number, lng: number) {
  const x = Math.min(88, Math.max(12, ((lng - 85.5) / 0.8) * 76 + 12));
  const y = Math.min(84, Math.max(14, (1 - (lat - 20.0) / 0.85) * 70 + 14));
  return { left: `${x.toFixed(1)}%`, top: `${y.toFixed(1)}%` };
}

export default function AdminDashboardPage() {
  const [selectedSite, setSelectedSite] = useState<SiteProject>(SITES[0]);
  const [timeframe, setTimeframe] = useState<'This Week' | 'This Month'>('This Week');
  const [statusFilter, setStatusFilter] = useState<string>('ALL');
  const [billFilter, setBillFilter] = useState<string>('ALL');

  useEffect(() => {
    const id = setInterval(() => {
      // Auto-refresh interval hook
    }, 60_000);
    return () => clearInterval(id);
  }, []);

  const activeTowerSites = SITES.filter((s) => s.placeType === 'TOWER_SITE' && s.status !== 'COMPLETED');
  const filteredSites = activeTowerSites.filter((s) =>
    statusFilter === 'ALL' ? true : s.status === statusFilter,
  );
  const workersToday = SITES.reduce((acc, s) => acc + s.workersToday, 0);
  const pendingApprovals = INITIAL_APPROVALS.filter((a) => a.status === 'SUBMITTED');
  const pendingAmountPaise = pendingApprovals.reduce((acc, a) => acc + a.amountPaise, 0);
  const openFlags = INITIAL_FLAGS.filter((f) => f.status === 'OPEN');
  const flagsAtRiskPaise = openFlags.reduce((acc, f) => acc + f.amountAtRiskPaise, 0);
  const spentTodayPaise = 1840000;

  const alerts = [
    ...activeTowerSites
      .filter((s) => s.status === 'DELAYED')
      .map((s) => ({
        id: `delay-${s.id}`,
        tone: 'amber' as const,
        siteId: s.id,
        text: `${s.code} (${s.name}) is delayed in ${s.stage} — Day ${s.dayCurrent} of ${s.dayTotal}`,
      })),
    ...activeTowerSites
      .filter((s) => s.allowanceDrawnPaise > s.allowanceBudgetPaise)
      .map((s) => ({
        id: `allow-${s.id}`,
        tone: 'rose' as const,
        siteId: s.id,
        text: `${s.code} allowance budget exceeded`,
      })),
    ...SUPERVISOR_CASH.filter((s) => s.unsyncedHours >= 24).map((s) => ({
      id: `sync-${s.id}`,
      tone: 'rose' as const,
      siteId: 'proj_cuttack_02',
      text: `${s.name} has not synced for ${s.unsyncedHours}h`,
    })),
  ];

  function exportSitesCsv() {
    const header = ['Code', 'Site Name', 'District', 'Operator', 'Status', 'Day', 'Stage', 'Spent (INR)', 'Supervisor'];
    const rows = filteredSites.map((s) => [
      s.code,
      s.name,
      s.district,
      s.operator,
      s.status,
      `${s.dayCurrent}/${s.dayTotal}`,
      s.stage,
      String(Math.round(s.spentPaise / 100)),
      s.supervisor,
    ]);
    const csv = [header, ...rows].map((r) => r.join(',')).join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'mb-active-sites.csv';
    a.click();
    URL.revokeObjectURL(url);
  }

  return (
    <div className="space-y-6">
      {/* Header matching reference */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900">Dashboard</h1>
          <p className="mt-0.5 text-sm text-slate-500">Overview of your tower construction operations</p>
        </div>
        <div className="flex items-center gap-2">
          <div className="inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-medium text-slate-700 shadow-xs">
            <Calendar className="h-3.5 w-3.5 text-slate-500" />
            <select
              value={timeframe}
              onChange={(e) => setTimeframe(e.target.value as 'This Week' | 'This Month')}
              className="bg-transparent font-semibold focus:outline-none"
            >
              <option value="This Week">This Week</option>
              <option value="This Month">This Month</option>
            </select>
          </div>
        </div>
      </div>

      {/* 4-column KPI strip matching reference card design */}
      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KpiTile
          href="/sites"
          label="Active Tower Sites"
          value={`${activeTowerSites.length} / 5`}
          trend="10%"
          trendUp
          subtext="vs last week"
          tone="default"
          icon={<RadioTower className="h-5 w-5" />}
        />
        <KpiTile
          href="/attendance"
          label="Workers Present"
          value={workersToday}
          trend="6%"
          trendUp
          subtext="vs last week"
          tone="success"
          icon={<Users className="h-5 w-5" />}
        />
        <KpiTile
          href="/approvals"
          label="Pending Approvals"
          value={pendingApprovals.length}
          trend="10%"
          trendUp={false}
          subtext={<MoneyText paise={pendingAmountPaise} />}
          tone="warning"
          icon={<Clock className="h-5 w-5" />}
        />
        <KpiTile
          href="/analysis"
          label="Spent Today"
          value={<MoneyText paise={spentTodayPaise} />}
          trend="18%"
          trendUp
          subtext="vs last week"
          tone="purple"
          icon={<IndianRupee className="h-5 w-5" />}
        />
      </section>

      {/* Main Table Card (Reference "Recent Deliveries" style) */}
      <section className="rounded-2xl border border-slate-200/90 bg-white shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
          <div className="flex items-center gap-2.5">
            <List className="h-4 w-4 text-slate-700" />
            <h2 className="text-base font-bold text-slate-900">Active Tower Sites</h2>
          </div>

          <div className="flex items-center gap-2.5">
            <div className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium text-slate-700">
              <Filter className="h-3.5 w-3.5 text-slate-500" />
              <select
                value={statusFilter}
                onChange={(e) => setStatusFilter(e.target.value)}
                className="bg-transparent font-medium focus:outline-none"
              >
                <option value="ALL">Filter: All</option>
                <option value="IN_PROGRESS">In Progress</option>
                <option value="DELAYED">Delayed</option>
                <option value="SURVEY">Survey</option>
              </select>
            </div>

            <button
              type="button"
              onClick={exportSitesCsv}
              className="inline-flex items-center gap-1.5 rounded-xl bg-[#EA580C] px-3.5 py-1.5 text-xs font-semibold text-white shadow-xs transition hover:bg-[#C2410C]"
            >
              <Download className="h-3.5 w-3.5" />
              Export
            </button>
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead>
              <tr className="border-y border-slate-200/80 bg-slate-50/90 text-xs font-semibold text-slate-600">
                <th className="px-5 py-3">Site ID</th>
                <th className="px-4 py-3">Project Name</th>
                <th className="px-4 py-3">Location</th>
                <th className="px-4 py-3">Supervisor</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3">Timeline / Spent</th>
                <th className="px-4 py-3 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {filteredSites.map((site) => (
                <tr key={site.id} className="transition hover:bg-slate-50/70">
                  <td className="px-5 py-3.5">
                    <Link href={`/sites/${site.id}`} className="font-semibold text-[#EA580C] hover:underline">
                      {site.code}
                    </Link>
                  </td>
                  <td className="px-4 py-3.5 font-medium text-slate-800">
                    {site.name}
                    <span className="ml-2 text-xs text-slate-400">({site.operator})</span>
                  </td>
                  <td className="px-4 py-3.5 text-slate-600">
                    <span className="inline-flex items-center gap-1">
                      <MapPin className="h-3.5 w-3.5 text-slate-400" />
                      {site.district}, Odisha
                    </span>
                  </td>
                  <td className="px-4 py-3.5 text-slate-700">{site.supervisor}</td>
                  <td className="px-4 py-3.5">
                    <StatusChip status={site.status} />
                  </td>
                  <td className="px-4 py-3.5">
                    <p className="text-xs font-semibold text-slate-900">
                      Day {site.dayCurrent} of {site.dayTotal}
                    </p>
                    <p className="text-[11px] text-slate-500">
                      <MoneyText paise={site.spentPaise} /> spent
                    </p>
                  </td>
                  <td className="px-4 py-3.5 text-right">
                    <Link
                      href={`/sites/${site.id}`}
                      className="inline-flex rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-700"
                      aria-label={`Open ${site.code}`}
                    >
                      <MoreVertical className="h-4 w-4" />
                    </Link>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="flex items-center justify-between border-t border-slate-100 px-5 py-3 text-xs text-slate-500">
          <span>
            Showing 1 to {filteredSites.length} of {activeTowerSites.length} active sites
          </span>
          <div className="flex items-center gap-1">
            <span className="inline-flex h-7 w-7 items-center justify-center rounded-lg bg-[#EA580C] font-semibold text-white">
              1
            </span>
          </div>
        </div>
      </section>

      {/* Supervisor Bills & Vouchers */}
      <section className="rounded-2xl border border-slate-200/90 bg-white shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
          <div className="flex items-center gap-2.5">
            <Receipt className="h-4 w-4 text-[#EA580C]" />
            <div>
              <h2 className="text-base font-bold text-slate-900">Supervisor Bills & Vouchers</h2>
              <p className="text-xs text-slate-500">Recent field bills, advances, and labour claims awaiting Owner review</p>
            </div>
          </div>

          <div className="flex items-center gap-2.5">
            <div className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium text-slate-700">
              <Filter className="h-3.5 w-3.5 text-slate-500" />
              <select
                value={billFilter}
                onChange={(e) => setBillFilter(e.target.value)}
                className="bg-transparent font-medium focus:outline-none"
              >
                <option value="ALL">All Bills</option>
                <option value="EXPENSE">Site Expenses</option>
                <option value="ADVANCE">Advances</option>
                <option value="LABOUR_BILL">Labour Bills</option>
              </select>
            </div>

            <Link
              href="/approvals"
              className="inline-flex items-center gap-1.5 rounded-xl bg-[#EA580C] px-3.5 py-1.5 text-xs font-semibold text-white shadow-xs transition hover:bg-[#C2410C]"
            >
              Review All ({pendingApprovals.length})
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead>
              <tr className="border-y border-slate-200/80 bg-slate-50/90 text-xs font-semibold text-slate-600">
                <th className="px-5 py-3">Bill / Voucher</th>
                <th className="px-4 py-3">Supervisor</th>
                <th className="px-4 py-3">Site</th>
                <th className="px-4 py-3">Category</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3 text-right">Amount</th>
                <th className="px-4 py-3 text-right">Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {INITIAL_APPROVALS.filter((b) => (billFilter === 'ALL' ? true : b.type === billFilter)).map((bill) => (
                <tr key={bill.id} className="transition hover:bg-slate-50/70">
                  <td className="px-5 py-3.5">
                    <p className="font-semibold text-slate-900">{bill.description}</p>
                    <p className="mt-0.5 inline-flex items-center gap-1 text-[11px] text-slate-500">
                      <Camera className="h-3 w-3 text-[#EA580C]" />
                      {bill.photoLabel} · <DateIST iso={bill.createdAt} includeTime />
                    </p>
                  </td>
                  <td className="px-4 py-3.5 font-medium text-slate-700">{bill.requester}</td>
                  <td className="px-4 py-3.5">
                    <Link href={`/sites/${bill.siteId}`} className="font-semibold text-[#EA580C] hover:underline">
                      {bill.siteCode}
                    </Link>
                  </td>
                  <td className="px-4 py-3.5 text-xs text-slate-600">{bill.category.replace(/_/g, ' ')}</td>
                  <td className="px-4 py-3.5">
                    <StatusChip status={bill.flags.length > 0 ? 'OPEN' : bill.status} />
                  </td>
                  <td className="px-4 py-3.5 text-right font-bold text-slate-900">
                    {bill.amountPaise > 0 ? <MoneyText paise={bill.amountPaise} /> : '—'}
                  </td>
                  <td className="px-4 py-3.5 text-right">
                    <Link
                      href="/approvals"
                      className="inline-flex items-center gap-1 rounded-lg border border-orange-200 bg-orange-50 px-2.5 py-1 text-xs font-semibold text-[#EA580C] hover:bg-orange-100"
                    >
                      Review
                    </Link>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {/* Odisha Map + Alerts & Flags */}
      <section className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <div className="rounded-2xl border border-slate-200/90 bg-white p-5 shadow-xs lg:col-span-2">
          <div className="mb-3 flex flex-wrap items-center justify-between gap-2">
            <div>
              <h2 className="text-base font-bold text-slate-900">Odisha Places Map</h2>
              <p className="text-xs text-slate-500">Click any pin to inspect site status and open its 11-tab workspace</p>
            </div>
            <Link
              href={`/sites/${selectedSite.id}`}
              className="inline-flex items-center gap-1 text-xs font-semibold text-[#EA580C] hover:underline"
            >
              Inspect {selectedSite.code} <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>

          <div
            className="relative h-56 w-full overflow-hidden rounded-xl border border-slate-200 bg-slate-50"
            style={{
              backgroundImage: 'radial-gradient(#cbd5e1 1px, transparent 1px)',
              backgroundSize: '20px 20px',
            }}
          >
            {SITES.map((site) => {
              const pos = projectPinPosition(site.lat, site.lng);
              const isSelected = selectedSite.id === site.id;
              return (
                <button
                  key={site.id}
                  type="button"
                  onClick={() => setSelectedSite(site)}
                  style={pos}
                  className={`absolute -translate-x-1/2 -translate-y-1/2 flex items-center gap-2 rounded-full border px-2.5 py-1 text-xs font-semibold shadow-sm transition ${
                    isSelected
                      ? 'z-20 scale-105 border-[#C2410C] bg-[#EA580C] text-white'
                      : 'z-10 border-slate-200 bg-white text-slate-800 hover:border-orange-400'
                  }`}
                >
                  <span className={`h-2 w-2 rounded-full ${STATUS_DOT[site.status] ?? 'bg-slate-400'}`} />
                  <span>{site.code}</span>
                </button>
              );
            })}
          </div>
        </div>

        <div className="rounded-2xl border border-slate-200/90 bg-white p-5 shadow-xs">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-base font-bold text-slate-900">Red Flags & Alerts</h2>
            <span className="inline-flex items-center gap-1 rounded-full bg-rose-50 px-2.5 py-0.5 text-xs font-semibold text-rose-700">
              <ShieldAlert className="h-3.5 w-3.5" />
              <MoneyText paise={flagsAtRiskPaise} />
            </span>
          </div>
          <div className="space-y-2.5">
            {alerts.map((alert) => (
              <Link
                key={alert.id}
                href={`/sites/${alert.siteId}`}
                className={`flex items-start gap-2.5 rounded-xl border p-3 text-xs transition hover:shadow-xs ${
                  alert.tone === 'rose'
                    ? 'border-rose-200 bg-rose-50/70 text-rose-900'
                    : 'border-amber-200 bg-amber-50/70 text-amber-900'
                }`}
              >
                <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" />
                <span>{alert.text}</span>
              </Link>
            ))}
          </div>
        </div>
      </section>
    </div>
  );
}
