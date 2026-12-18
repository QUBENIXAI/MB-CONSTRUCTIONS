'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { SITES } from '@/lib/mock-data';
import { MoneyText, StatusChip } from '@/components/ui/primitives';
import { MapPin, ArrowRight } from 'lucide-react';

export default function SitesListPage() {
  const [filter, setFilter] = useState<'ALL' | 'TOWER_SITE' | 'STORE'>('ALL');

  const visible = SITES.filter((s) => (filter === 'ALL' ? true : s.placeType === filter));

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Sites & Places</h1>
          <p className="text-sm text-slate-500">Tower construction sites, dismantling sites, and stores across Odisha</p>
        </div>
        <div className="flex gap-1.5 rounded-lg border border-slate-200 bg-white p-1">
          {(['ALL', 'TOWER_SITE', 'STORE'] as const).map((tab) => (
            <button
              key={tab}
              type="button"
              onClick={() => setFilter(tab)}
              className={`rounded-md px-3 py-1.5 text-xs font-semibold ${
                filter === tab ? 'bg-[#EA580C] text-white' : 'text-slate-600 hover:bg-slate-100'
              }`}
            >
              {tab === 'ALL' ? 'All Places' : tab === 'TOWER_SITE' ? 'Tower Sites' : 'Stores & HO'}
            </button>
          ))}
        </div>
      </div>

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        {visible.map((site) => (
          <div key={site.id} className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <div>
                <span className="text-xs font-semibold text-orange-600">{site.code}</span>
                <h2 className="text-lg font-bold text-slate-900">{site.name}</h2>
                <p className="mt-0.5 inline-flex items-center gap-1 text-xs text-slate-500">
                  <MapPin className="h-3.5 w-3.5" />
                  {site.district} · {site.operator} · {site.towerType}
                </p>
              </div>
              <StatusChip status={site.status} />
            </div>

            <div className="mt-4 grid grid-cols-3 gap-2 rounded-lg bg-slate-50 p-3 text-xs">
              <div>
                <p className="text-slate-500">Timeline</p>
                <p className="font-semibold text-slate-900">
                  {site.placeType === 'TOWER_SITE' ? `Day ${site.dayCurrent}/${site.dayTotal}` : 'Store'}
                </p>
              </div>
              <div>
                <p className="text-slate-500">Spent</p>
                <p className="font-semibold text-slate-900">
                  <MoneyText paise={site.spentPaise} />
                </p>
              </div>
              <div>
                <p className="text-slate-500">Supervisor</p>
                <p className="truncate font-semibold text-slate-900">{site.supervisor}</p>
              </div>
            </div>

            <div className="mt-4 flex items-center justify-between">
              <span className="text-xs text-slate-500">Stage: {site.stage}</span>
              <Link
                href={`/sites/${site.id}`}
                className="inline-flex items-center gap-1 text-xs font-semibold text-orange-600 hover:underline"
              >
                Open workspace <ArrowRight className="h-3.5 w-3.5" />
              </Link>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
