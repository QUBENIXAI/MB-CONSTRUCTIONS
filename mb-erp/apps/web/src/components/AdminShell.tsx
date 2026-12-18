'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import { INITIAL_APPROVALS, INITIAL_FLAGS, SITES } from '@/lib/mock-data';
import {
  LayoutDashboard,
  CheckSquare,
  RadioTower,
  CalendarDays,
  Wallet,
  Receipt,
  Flag,
  Users,
  Briefcase,
  BarChart3,
  FileSpreadsheet,
  Upload,
  Settings,
  LogOut,
  Menu,
  X,
  Building2,
  Search,
  Calendar,
  Bell,
  ChevronRight,
  ChevronDown,
} from 'lucide-react';

export function AdminShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const [mobileOpen, setMobileOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  const [user, setUser] = useState<{ name: string; role: string; email: string } | null>(null);

  const pendingApprovals = INITIAL_APPROVALS.filter((a) => a.status === 'SUBMITTED').length;
  const openFlags = INITIAL_FLAGS.filter((f) => f.status === 'OPEN').length;

  const navItems = [
    { href: '/', label: 'Dashboard', icon: LayoutDashboard },
    { href: '/approvals', label: 'Approvals', icon: CheckSquare, badge: pendingApprovals },
    { href: '/sites', label: 'Sites', icon: RadioTower },
    { href: '/attendance', label: 'Attendance', icon: CalendarDays },
    { href: '/cash', label: 'Cash & Advances', icon: Wallet },
    { href: '/labour-bills', label: 'Labour Bills', icon: Receipt },
    { href: '/contractors', label: 'Contractors', icon: Briefcase },
    { href: '/workers', label: 'Workers', icon: Users },
    { href: '/flags', label: 'Red Flags', icon: Flag, badge: openFlags },
    { href: '/analysis', label: 'Analytics', icon: BarChart3 },
    { href: '/reports', label: 'Reports', icon: FileSpreadsheet },
    { href: '/imports', label: 'Excel Imports', icon: Upload },
    { href: '/settings', label: 'Settings', icon: Settings },
  ];

  useEffect(() => {
    fetch('/api/session/me')
      .then((r) => (r.ok ? r.json() : null))
      .then((d) => {
        if (d?.user) setUser(d.user);
      })
      .catch(() => {});
  }, []);

  async function handleLogout() {
    await fetch('/api/session/logout', { method: 'POST' });
    router.push('/login');
    router.refresh();
  }

  function handleSearchSubmit(e: React.FormEvent) {
    e.preventDefault();
    const q = searchQuery.trim().toLowerCase();
    if (!q) return;
    const match = SITES.find(
      (s) => s.code.toLowerCase().includes(q) || s.name.toLowerCase().includes(q) || s.district.toLowerCase().includes(q),
    );
    if (match) {
      router.push(`/sites/${match.id}`);
      setSearchQuery('');
    } else {
      router.push('/sites');
    }
  }

  const todayFormatted = new Intl.DateTimeFormat('en-US', {
    timeZone: 'Asia/Kolkata',
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  }).format(new Date());

  const navContent = (
    <div className="flex h-full flex-col bg-gradient-to-b from-[#C2410C] to-[#9A3412] text-white">
      {/* Brand */}
      <div className="flex items-center justify-between px-4 py-4">
        <Link href="/" className="flex items-center gap-2.5">
          <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-white/15 text-white">
            <Building2 className="h-4 w-4" />
          </div>
          <div>
            <p className="text-sm font-bold tracking-tight text-white">MB Constructions</p>
            <p className="text-[10px] text-orange-100/90">Controlling Tower Sites</p>
          </div>
        </Link>
        <button
          onClick={() => setMobileOpen(false)}
          className="rounded-lg p-1 text-orange-100 hover:bg-white/10 hover:text-white lg:hidden"
          aria-label="Close navigation"
        >
          <X className="h-5 w-5" />
        </button>
      </div>

      {/* Navigation */}
      <nav className="flex-1 space-y-0.5 overflow-y-auto px-2.5 py-1">
        {navItems.map((item) => {
          const active =
            item.href === '/'
              ? pathname === '/'
              : pathname === item.href || pathname.startsWith(`${item.href}/`);
          const Icon = item.icon;
          return (
            <Link
              key={item.href}
              href={item.href}
              onClick={() => setMobileOpen(false)}
              className={`flex items-center justify-between rounded-xl px-3 py-2 text-[12.5px] font-medium transition ${
                active
                  ? 'bg-[#F97316] text-white shadow-sm'
                  : 'text-orange-50/85 hover:bg-white/10 hover:text-white'
              }`}
            >
              <span className="flex items-center gap-2.5">
                <Icon className="h-4 w-4 shrink-0" />
                <span>{item.label}</span>
              </span>
              {item.badge !== undefined && item.badge > 0 && (
                <span className="rounded-full bg-white/20 px-1.5 py-0.5 text-[10px] font-bold text-white">
                  {item.badge}
                </span>
              )}
            </Link>
          );
        })}
      </nav>

      {/* Bottom Action Card */}
      <div className="p-3">
        <div className="rounded-xl bg-white/10 p-3 backdrop-blur-xs">
          <p className="text-[11px] font-medium leading-snug text-orange-50">
            Verify site bills & approvals in real time
          </p>
          <Link
            href="/approvals"
            className="mt-2.5 flex w-full items-center justify-between rounded-lg bg-white px-3 py-1.5 text-[11px] font-bold text-[#9A3412] shadow-xs transition hover:bg-orange-50"
          >
            <span>Review Inbox ({pendingApprovals})</span>
            <ChevronRight className="h-3.5 w-3.5" />
          </Link>
        </div>

        <button
          onClick={handleLogout}
          className="mt-2 flex w-full items-center justify-center gap-2 rounded-xl px-3 py-1.5 text-xs font-medium text-orange-100 transition hover:bg-white/10 hover:text-white"
        >
          <LogOut className="h-3.5 w-3.5" />
          Sign out
        </button>
      </div>
    </div>
  );

  return (
    <div className="flex min-h-screen bg-[#F5F7FB]">
      <aside className="hidden w-56 shrink-0 lg:sticky lg:top-0 lg:block lg:h-screen">{navContent}</aside>

      {mobileOpen && (
        <div className="fixed inset-0 z-50 flex lg:hidden">
          <div className="w-64">{navContent}</div>
          <div className="flex-1 bg-slate-950/50 backdrop-blur-xs" onClick={() => setMobileOpen(false)} />
        </div>
      )}

      <div className="flex min-w-0 flex-1 flex-col">
        {/* Top Bar matching reference */}
        <header className="sticky top-0 z-30 flex items-center justify-between gap-4 border-b border-slate-200/80 bg-white px-4 py-3 lg:px-8">
          <div className="flex flex-1 items-center gap-3">
            <button
              onClick={() => setMobileOpen(true)}
              className="rounded-lg border border-slate-200 p-1.5 text-slate-600 hover:bg-slate-50 lg:hidden"
              aria-label="Open navigation"
            >
              <Menu className="h-5 w-5" />
            </button>

            <form onSubmit={handleSearchSubmit} className="relative w-full max-w-sm">
              <Search className="pointer-events-none absolute left-3 top-2.5 h-4 w-4 text-slate-400" />
              <input
                type="search"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder="Search sites, supervisors, approvals..."
                className="w-full rounded-xl border border-slate-200 bg-slate-50/70 py-2 pl-9 pr-14 text-xs text-slate-700 placeholder:text-slate-400 focus:border-orange-500 focus:bg-white focus:outline-none"
              />
              <kbd className="pointer-events-none absolute right-2.5 top-1.5 hidden rounded-md border border-slate-200 bg-white px-1.5 py-0.5 text-[10px] font-medium text-slate-400 sm:inline-block">
                Ctrl + K
              </kbd>
            </form>
          </div>

          <div className="flex items-center gap-4">
            <div className="hidden items-center gap-2 rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium text-slate-700 md:inline-flex">
              <Calendar className="h-3.5 w-3.5 text-slate-500" />
              <span>{todayFormatted}</span>
              <ChevronDown className="h-3.5 w-3.5 text-slate-400" />
            </div>

            <Link
              href="/flags"
              className="relative rounded-xl p-2 text-slate-600 transition hover:bg-slate-100"
              aria-label="Red flags and alerts"
            >
              <Bell className="h-5 w-5" />
              {openFlags > 0 && (
                <span className="absolute right-1.5 top-1.5 h-2 w-2 rounded-full bg-rose-500 ring-2 ring-white" />
              )}
            </Link>

            <div className="flex items-center gap-2.5 pl-1">
              <div className="relative flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-[#EA580C] text-xs font-bold text-white">
                {(user?.name ?? 'MB').slice(0, 2).toUpperCase()}
                <span className="absolute bottom-0 right-0 h-2.5 w-2.5 rounded-full bg-emerald-500 ring-2 ring-white" />
              </div>
              <div className="hidden text-left sm:block">
                <p className="text-xs font-semibold text-slate-900">{user?.name ?? 'Manoj Behera'}</p>
                <p className="text-[11px] text-slate-500">{user?.role === 'OWNER' ? 'Owner / Head Admin' : user?.role ?? 'Owner / Head Admin'}</p>
              </div>
            </div>
          </div>
        </header>

        <main className="mx-auto w-full max-w-7xl flex-1 p-4 lg:p-8">{children}</main>
      </div>
    </div>
  );
}
