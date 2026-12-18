'use client';

import React from 'react';
import Link from 'next/link';
import { formatDateIST, formatMoney } from '@/lib/format';
import { AlertTriangle, ArrowUpRight, Info, CheckCircle2, X } from 'lucide-react';

export function MoneyText({
  paise,
  showDecimals = false,
  className = '',
}: {
  paise: number | bigint;
  showDecimals?: boolean;
  className?: string;
}) {
  return <span className={`tabular-nums ${className}`}>{formatMoney(paise, showDecimals)}</span>;
}

export function DateIST({ iso, includeTime = false }: { iso: string; includeTime?: boolean }) {
  return <span className="tabular-nums">{formatDateIST(iso, includeTime)}</span>;
}

const STATUS_STYLES: Record<string, { badge: string; dot: string }> = {
  IN_PROGRESS: { badge: 'bg-emerald-50 text-emerald-700', dot: 'bg-emerald-500' },
  APPROVED: { badge: 'bg-emerald-50 text-emerald-700', dot: 'bg-emerald-500' },
  PAID: { badge: 'bg-emerald-50 text-emerald-700', dot: 'bg-emerald-500' },
  DONE: { badge: 'bg-emerald-50 text-emerald-700', dot: 'bg-emerald-500' },
  SURVEY: { badge: 'bg-indigo-50 text-indigo-700', dot: 'bg-indigo-500' },
  SUBMITTED: { badge: 'bg-amber-50 text-amber-800', dot: 'bg-amber-500' },
  DELAYED: { badge: 'bg-amber-50 text-amber-800', dot: 'bg-amber-500' },
  DRAFT: { badge: 'bg-slate-100 text-slate-700', dot: 'bg-slate-400' },
  PENDING: { badge: 'bg-slate-100 text-slate-600', dot: 'bg-slate-400' },
  COMPLETED: { badge: 'bg-slate-100 text-slate-700', dot: 'bg-slate-400' },
  REJECTED: { badge: 'bg-rose-50 text-rose-700', dot: 'bg-rose-500' },
  OPEN: { badge: 'bg-rose-50 text-rose-700', dot: 'bg-rose-500' },
  ACCEPTED: { badge: 'bg-blue-50 text-blue-700', dot: 'bg-blue-500' },
};

export function StatusChip({ status }: { status: string }) {
  const cfg = STATUS_STYLES[status] ?? { badge: 'bg-slate-100 text-slate-700', dot: 'bg-slate-400' };
  return (
    <span className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-[11px] font-semibold uppercase tracking-wide ${cfg.badge}`}>
      <span className={`h-1.5 w-1.5 rounded-full ${cfg.dot}`} />
      {status.replace(/_/g, ' ')}
    </span>
  );
}

export function FlagChip({
  severity,
  label,
}: {
  severity: 'HIGH' | 'MEDIUM' | 'INFO';
  label: string;
}) {
  const styles =
    severity === 'HIGH'
      ? 'bg-rose-50 text-rose-700'
      : severity === 'MEDIUM'
        ? 'bg-amber-50 text-amber-800'
        : 'bg-blue-50 text-blue-700';

  const Icon = severity === 'INFO' ? Info : AlertTriangle;
  return (
    <span className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-[11px] font-semibold ${styles}`}>
      <Icon className="h-3 w-3" />
      {label}
    </span>
  );
}

export function KpiTile({
  label,
  value,
  subtext,
  trend,
  trendUp = true,
  tone = 'default',
  icon,
  href,
}: {
  label: string;
  value: React.ReactNode;
  subtext?: React.ReactNode;
  trend?: string;
  trendUp?: boolean;
  tone?: 'default' | 'warning' | 'danger' | 'success' | 'purple';
  icon?: React.ReactNode;
  href?: string;
}) {
  const iconBg =
    tone === 'danger'
      ? 'bg-rose-100 text-rose-600'
      : tone === 'warning'
        ? 'bg-amber-100 text-amber-600'
        : tone === 'success'
          ? 'bg-emerald-100 text-emerald-600'
          : tone === 'purple'
            ? 'bg-purple-100 text-purple-600'
            : 'bg-orange-100 text-orange-700';

  const content = (
    <div
      className={`group flex h-full flex-col justify-between rounded-2xl border border-slate-200/90 bg-white p-4 shadow-xs transition-all ${
        href ? 'hover:-translate-y-0.5 hover:border-orange-300 hover:shadow-md' : ''
      }`}
    >
      <div className="flex items-center gap-3.5">
        {icon && (
          <div className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-xl ${iconBg}`}>
            {icon}
          </div>
        )}
        <div className="min-w-0">
          <p className="truncate text-xs font-medium text-slate-500">{label}</p>
          <div className="mt-0.5 text-2xl font-bold tracking-tight text-slate-900">{value}</div>
        </div>
      </div>

      <div className="mt-3.5 flex items-center justify-between gap-2 pt-1">
        <div className="text-[11px]">
          {trend ? (
            <span className={`font-semibold ${trendUp ? 'text-emerald-600' : 'text-rose-600'}`}>
              {trendUp ? '↑' : '↓'} {trend}
            </span>
          ) : null}
          {subtext && <span className="ml-1 text-slate-500">{subtext}</span>}
        </div>
        {href && (
          <span className="inline-flex h-6 w-6 items-center justify-center rounded-lg bg-slate-50 text-slate-400 transition group-hover:bg-orange-50 group-hover:text-[#EA580C]">
            <ArrowUpRight className="h-3.5 w-3.5" />
          </span>
        )}
      </div>
    </div>
  );

  if (href) {
    return (
      <Link href={href} className="block h-full">
        {content}
      </Link>
    );
  }
  return content;
}

export function EmptyState({
  title,
  description,
}: {
  title: string;
  description: string;
}) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-slate-300 bg-white p-12 text-center">
      <div className="flex h-12 w-12 items-center justify-center rounded-full bg-blue-50 text-blue-600">
        <CheckCircle2 className="h-6 w-6" />
      </div>
      <h3 className="mt-3 text-sm font-semibold text-slate-900">{title}</h3>
      <p className="mt-1 max-w-md text-xs text-slate-500">{description}</p>
    </div>
  );
}

export function ConfirmDialog({
  open,
  title,
  description,
  confirmLabel = 'Confirm',
  onConfirm,
  onCancel,
}: {
  open: boolean;
  title: string;
  description: string;
  confirmLabel?: string;
  onConfirm: () => void;
  onCancel: () => void;
}) {
  if (!open) return null;
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/50 p-4 backdrop-blur-xs">
      <div className="w-full max-w-md rounded-2xl border border-slate-200 bg-white p-6 shadow-xl">
        <div className="flex items-start justify-between">
          <h3 className="text-base font-semibold text-slate-900">{title}</h3>
          <button onClick={onCancel} className="rounded-lg p-1 text-slate-400 hover:bg-slate-100 hover:text-slate-600">
            <X className="h-4 w-4" />
          </button>
        </div>
        <p className="mt-2 text-sm text-slate-600">{description}</p>
        <div className="mt-6 flex justify-end gap-2">
          <button
            type="button"
            onClick={onCancel}
            className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-medium text-slate-700 hover:bg-slate-50"
          >
            Cancel
          </button>
          <button
            type="button"
            onClick={onConfirm}
            className="rounded-xl bg-[#EA580C] px-4 py-2 text-sm font-semibold text-white hover:bg-[#C2410C]"
          >
            {confirmLabel}
          </button>
        </div>
      </div>
    </div>
  );
}
