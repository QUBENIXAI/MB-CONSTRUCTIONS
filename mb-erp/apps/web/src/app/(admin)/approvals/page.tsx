'use client';

import React, { useEffect, useMemo, useState } from 'react';
import { INITIAL_APPROVALS, ApprovalItem } from '@/lib/mock-data';
import { ConfirmDialog, DateIST, EmptyState, FlagChip, MoneyText, StatusChip } from '@/components/ui/primitives';
import { Camera, Check, CheckCheck, MapPin, X } from 'lucide-react';

export default function ApprovalsPage() {
  const [items, setItems] = useState<ApprovalItem[]>(INITIAL_APPROVALS);
  const [typeFilter, setTypeFilter] = useState<string>('ALL');
  const [flaggedOnly, setFlaggedOnly] = useState(false);
  const [selectedId, setSelectedId] = useState<string>(INITIAL_APPROVALS[0]?.id ?? '');
  const [rejectReason, setRejectReason] = useState('');
  const [editAmountRupees, setEditAmountRupees] = useState<string>('');
  const [bulkConfirmOpen, setBulkConfirmOpen] = useState(false);

  const filtered = useMemo(() => {
    return items.filter((item) => {
      if (item.status !== 'SUBMITTED') return false;
      if (typeFilter !== 'ALL' && item.type !== typeFilter) return false;
      if (flaggedOnly && item.flags.length === 0) return false;
      return true;
    });
  }, [items, typeFilter, flaggedOnly]);

  const selected = filtered.find((i) => i.id === selectedId) ?? filtered[0] ?? null;

  useEffect(() => {
    if (selected) {
      setEditAmountRupees(String(Math.round(selected.amountPaise / 100)));
    }
  }, [selected?.id]);

  function handleDecision(id: string, status: 'APPROVED' | 'REJECTED', overridePaise?: number) {
    if (status === 'REJECTED' && !rejectReason.trim()) {
      alert('Please enter a rejection reason.');
      return;
    }
    setItems((prev) =>
      prev.map((item) =>
        item.id === id
          ? {
              ...item,
              status,
              amountPaise: overridePaise ?? item.amountPaise,
            }
          : item,
      ),
    );
    setRejectReason('');
  }

  // Keyboard shortcuts: J/K move, A approve, R reject
  useEffect(() => {
    function onKeyDown(e: KeyboardEvent) {
      if (e.target instanceof HTMLInputElement || e.target instanceof HTMLTextAreaElement) return;
      if (filtered.length === 0) return;
      const idx = filtered.findIndex((i) => i.id === selected?.id);
      if (e.key.toLowerCase() === 'j') {
        const next = filtered[Math.min(filtered.length - 1, idx + 1)];
        if (next) setSelectedId(next.id);
      } else if (e.key.toLowerCase() === 'k') {
        const prev = filtered[Math.max(0, idx - 1)];
        if (prev) setSelectedId(prev.id);
      } else if (e.key.toLowerCase() === 'a' && selected) {
        handleDecision(selected.id, 'APPROVED');
      }
    }
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [filtered, selected]);

  const unflaggedSubmitted = filtered.filter((i) => i.flags.length === 0);
  const unflaggedTotalPaise = unflaggedSubmitted.reduce((acc, i) => acc + i.amountPaise, 0);

  function handleBulkApprove() {
    const ids = new Set(unflaggedSubmitted.map((i) => i.id));
    setItems((prev) => prev.map((item) => (ids.has(item.id) ? { ...item, status: 'APPROVED' } : item)));
    setBulkConfirmOpen(false);
  }

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Approval Inbox</h1>
          <p className="text-sm text-slate-500">
            Only the Owner approves money · Shortcuts: <kbd className="rounded border px-1.5 py-0.5 text-xs">J</kbd>/<kbd className="rounded border px-1.5 py-0.5 text-xs">K</kbd> navigate, <kbd className="rounded border px-1.5 py-0.5 text-xs">A</kbd> approve
          </p>
        </div>

        <button
          type="button"
          disabled={unflaggedSubmitted.length === 0}
          onClick={() => setBulkConfirmOpen(true)}
          className="inline-flex items-center gap-2 rounded-lg bg-[#EA580C] px-3.5 py-2 text-sm font-semibold text-white hover:bg-[#C2410C] disabled:opacity-50"
        >
          <CheckCheck className="h-4 w-4" />
          Bulk Approve Unflagged ({unflaggedSubmitted.length})
        </button>
      </div>

      {/* Filters */}
      <div className="flex flex-wrap items-center gap-3 rounded-xl border border-slate-200 bg-white p-3">
        <select
          value={typeFilter}
          onChange={(e) => setTypeFilter(e.target.value)}
          className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
        >
          <option value="ALL">All Types</option>
          <option value="EXPENSE">Expenses</option>
          <option value="ESTIMATE">Estimates</option>
          <option value="ADVANCE">Advances</option>
          <option value="LABOUR_BILL">Labour Bills</option>
          <option value="SURVEY">Surveys</option>
        </select>

        <label className="inline-flex cursor-pointer items-center gap-2 text-sm text-slate-700">
          <input
            type="checkbox"
            checked={flaggedOnly}
            onChange={(e) => setFlaggedOnly(e.target.checked)}
            className="h-4 w-4 rounded border-slate-300 text-orange-600"
          />
          Flagged only
        </label>
      </div>

      {filtered.length === 0 ? (
        <EmptyState
          title="All caught up"
          description="There are no pending approvals matching your current filters."
        />
      ) : (
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-5">
          {/* List */}
          <div className="space-y-2.5 lg:col-span-2">
            {filtered.map((item) => {
              const active = selected?.id === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => setSelectedId(item.id)}
                  className={`w-full rounded-xl border p-4 text-left transition ${
                    active
                      ? 'border-orange-500 bg-orange-50/40 ring-1 ring-orange-500'
                      : 'border-slate-200 bg-white hover:border-slate-300'
                  }`}
                >
                  <div className="flex items-start justify-between gap-2">
                    <div>
                      <span className="text-xs font-semibold text-orange-600">
                        {item.type.replace(/_/g, ' ')} · {item.siteCode}
                      </span>
                      <p className="mt-0.5 text-sm font-semibold text-slate-900">{item.description}</p>
                      <p className="mt-1 text-xs text-slate-500">
                        {item.requester} · {item.ageHours}h ago
                      </p>
                    </div>
                    <div className="text-right">
                      <p className="text-sm font-bold text-slate-900">
                        {item.amountPaise > 0 ? <MoneyText paise={item.amountPaise} /> : '—'}
                      </p>
                    </div>
                  </div>
                  {item.flags.length > 0 && (
                    <div className="mt-2.5 flex flex-wrap gap-1.5">
                      {item.flags.map((f) => (
                        <FlagChip key={f.code} severity={f.severity} label={f.code} />
                      ))}
                    </div>
                  )}
                </button>
              );
            })}
          </div>

          {/* Detail Drawer */}
          {selected && (
            <div className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm lg:col-span-3">
              <div className="flex flex-wrap items-start justify-between gap-3 border-b border-slate-100 pb-4">
                <div>
                  <span className="text-xs font-semibold uppercase text-orange-600">
                    {selected.type.replace(/_/g, ' ')} · {selected.siteCode} ({selected.siteName})
                  </span>
                  <h2 className="mt-1 text-lg font-bold text-slate-900">{selected.description}</h2>
                  <p className="mt-1 text-xs text-slate-500">
                    Requested by {selected.requester} on <DateIST iso={selected.createdAt} includeTime />
                  </p>
                </div>
                <StatusChip status={selected.status} />
              </div>

              {/* Photo & GPS Verification */}
              <div className="mt-4 rounded-xl border border-slate-200 bg-slate-50 p-4">
                <div className="flex items-center justify-between text-xs text-slate-600">
                  <span className="inline-flex items-center gap-1.5 font-medium text-slate-800">
                    <Camera className="h-4 w-4 text-orange-600" />
                    {selected.photoLabel}
                  </span>
                  <span className="inline-flex items-center gap-1 font-medium text-emerald-700">
                    <MapPin className="h-3.5 w-3.5" />
                    {selected.distanceFromSiteM} m from site pin
                  </span>
                </div>
                <div className="mt-3 flex h-36 items-center justify-center rounded-lg border border-dashed border-slate-300 bg-white text-xs text-slate-400">
                  Watermarked Proof Photo Preview (GPS + IST Timestamp Verified)
                </div>
              </div>

              {/* Estimate vs Actual */}
              <div className="mt-4 grid grid-cols-2 gap-3 rounded-lg border border-slate-200 p-3 text-sm">
                <div>
                  <p className="text-xs text-slate-500">Claimed / Requested</p>
                  <p className="font-bold text-slate-900">
                    <MoneyText paise={selected.amountPaise} />
                  </p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Approved Estimate Line</p>
                  <p className="font-semibold text-slate-700">
                    {selected.estimateAmountPaise ? <MoneyText paise={selected.estimateAmountPaise} /> : 'N/A'}
                  </p>
                </div>
              </div>

              {/* Flag Evidence */}
              {selected.flags.length > 0 && (
                <div className="mt-4 space-y-2">
                  {selected.flags.map((flag) => (
                    <div key={flag.code} className="rounded-lg border border-rose-200 bg-rose-50 p-3 text-xs text-rose-800">
                      <p className="font-semibold">{flag.code}</p>
                      <p className="mt-0.5">{flag.message}</p>
                    </div>
                  ))}
                </div>
              )}

              {/* Actions */}
              <div className="mt-5 space-y-3 border-t border-slate-100 pt-4">
                <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                  <div>
                    <label className="block text-xs font-medium text-slate-600">Edit Approved Amount (₹)</label>
                    <input
                      type="number"
                      value={editAmountRupees}
                      onChange={(e) => setEditAmountRupees(e.target.value)}
                      className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-medium text-slate-600">Rejection Reason (required to reject)</label>
                    <input
                      type="text"
                      value={rejectReason}
                      onChange={(e) => setRejectReason(e.target.value)}
                      placeholder="e.g., Duplicate voucher or missing bill"
                      className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
                    />
                  </div>
                </div>

                <div className="flex flex-wrap gap-2">
                  <button
                    type="button"
                    onClick={() => handleDecision(selected.id, 'APPROVED')}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#EA580C] px-4 py-2 text-sm font-semibold text-white hover:bg-[#C2410C]"
                  >
                    <Check className="h-4 w-4" />
                    Approve
                  </button>
                  <button
                    type="button"
                    onClick={() =>
                      handleDecision(
                        selected.id,
                        'APPROVED',
                        Math.max(0, Math.round(Number(editAmountRupees || 0) * 100)),
                      )
                    }
                    className="rounded-lg border border-orange-500 px-4 py-2 text-sm font-semibold text-orange-600 hover:bg-orange-50"
                  >
                    Edit & Approve
                  </button>
                  <button
                    type="button"
                    onClick={() => handleDecision(selected.id, 'REJECTED')}
                    className="inline-flex items-center gap-1.5 rounded-lg border border-rose-300 bg-rose-50 px-4 py-2 text-sm font-semibold text-rose-700 hover:bg-rose-100"
                  >
                    <X className="h-4 w-4" />
                    Reject
                  </button>
                </div>
              </div>
            </div>
          )}
        </div>
      )}

      <ConfirmDialog
        open={bulkConfirmOpen}
        title="Bulk Approve Unflagged Items"
        description={`Approve ${unflaggedSubmitted.length} unflagged item(s) totalling ₹${Math.round(unflaggedTotalPaise / 100).toLocaleString('en-IN')}? Flagged items will remain in your inbox.`}
        confirmLabel="Approve All Unflagged"
        onConfirm={handleBulkApprove}
        onCancel={() => setBulkConfirmOpen(false)}
      />
    </div>
  );
}
