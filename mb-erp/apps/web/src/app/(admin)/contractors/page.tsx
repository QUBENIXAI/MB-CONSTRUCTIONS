'use client';

import React, { useEffect, useState } from 'react';
import { Plus, X } from 'lucide-react';
import { CONTRACTORS, type ContractorAccount } from '@/lib/mock-data';
import { MoneyText, StatusChip } from '@/components/ui/primitives';

const STORAGE_KEY = 'mb_erp_contractors';

export default function ContractorsPage() {
  const [contractors, setContractors] = useState<ContractorAccount[]>(CONTRACTORS);
  const [modalOpen, setModalOpen] = useState(false);

  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [activeWorkers, setActiveWorkers] = useState('0');
  const [workPayableRupees, setWorkPayableRupees] = useState('0');
  const [lastBillPeriod, setLastBillPeriod] = useState('01–15 Dec 2026');
  const [lastBillStatus, setLastBillStatus] = useState<ContractorAccount['lastBillStatus']>('DRAFT');
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    try {
      const saved = window.localStorage.getItem(STORAGE_KEY);
      if (saved) {
        const parsed = JSON.parse(saved) as ContractorAccount[];
        if (Array.isArray(parsed) && parsed.length > 0) {
          setContractors(parsed);
        }
      }
    } catch {
      // Ignore invalid local storage
    }
  }, []);

  function resetForm() {
    setName('');
    setPhone('');
    setActiveWorkers('0');
    setWorkPayableRupees('0');
    setLastBillPeriod('01–15 Dec 2026');
    setLastBillStatus('DRAFT');
    setError(null);
  }

  function handleAddContractor(e: React.FormEvent) {
    e.preventDefault();
    const trimmedName = name.trim();
    const digits = phone.replace(/\D/g, '');
    const normalizedDigits = digits.length === 12 && digits.startsWith('91') ? digits.slice(2) : digits;

    if (!trimmedName) {
      setError('Contractor name is required.');
      return;
    }
    if (!/^[6-9]\d{9}$/.test(normalizedDigits)) {
      setError('Enter a valid 10-digit Indian mobile number.');
      return;
    }

    const workersNum = Math.max(0, parseInt(activeWorkers, 10) || 0);
    const payablePaise = Math.max(0, Math.round((parseFloat(workPayableRupees) || 0) * 100));

    const newContractor: ContractorAccount = {
      id: `con_${Date.now()}`,
      name: trimmedName,
      phone: `+91 ${normalizedDigits.slice(0, 5)} ${normalizedDigits.slice(5)}`,
      activeWorkers: workersNum,
      workPayablePaise: payablePaise,
      nonWorkBalancePaise: 0,
      lastBillPeriod: lastBillPeriod.trim() || '01–15 Dec 2026',
      lastBillStatus,
    };

    const updated = [newContractor, ...contractors];
    setContractors(updated);
    try {
      window.localStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
    } catch {
      // Ignore storage quota errors
    }

    resetForm();
    setModalOpen(false);
  }

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Contractors</h1>
          <p className="text-sm text-slate-500">
            Running contractor accounts with work payables separated from NON_WORK items
          </p>
        </div>
        <button
          type="button"
          onClick={() => {
            resetForm();
            setModalOpen(true);
          }}
          className="inline-flex items-center gap-2 rounded-lg bg-[#EA580C] px-4 py-2 text-sm font-semibold text-white shadow-sm transition hover:bg-[#C2410C]"
        >
          <Plus className="h-4 w-4" />
          Add Contractor
        </button>
      </div>

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        {contractors.map((c) => (
          <div key={c.id} className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
            <div className="flex items-start justify-between">
              <div>
                <h2 className="text-lg font-bold text-slate-900">{c.name}</h2>
                <p className="text-xs text-slate-500">
                  {c.phone} · {c.activeWorkers} active workers
                </p>
              </div>
              <StatusChip status={c.lastBillStatus} />
            </div>

            <div className="mt-4 grid grid-cols-2 gap-3 rounded-lg bg-slate-50 p-3 text-sm">
              <div>
                <p className="text-xs text-slate-500">Work Payable</p>
                <p className="font-bold text-slate-900">
                  <MoneyText paise={c.workPayablePaise} />
                </p>
              </div>
              <div>
                <p className="text-xs text-slate-500">NON_WORK Balance (Separated)</p>
                <p className="font-bold text-amber-700">
                  <MoneyText paise={c.nonWorkBalancePaise} />
                </p>
              </div>
            </div>
            <p className="mt-3 text-xs text-slate-500">Latest bill period: {c.lastBillPeriod}</p>
          </div>
        ))}
      </div>

      {modalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/50 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="flex items-center justify-between border-b border-slate-100 pb-3">
              <h2 className="text-lg font-bold text-slate-900">Add Contractor</h2>
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                className="rounded-lg p-1 text-slate-400 hover:bg-slate-100 hover:text-slate-600"
                aria-label="Close"
              >
                <X className="h-5 w-5" />
              </button>
            </div>

            <form onSubmit={handleAddContractor} className="mt-4 space-y-4">
              {error && (
                <div className="rounded-lg bg-rose-50 px-3 py-2 text-xs font-medium text-rose-700">
                  {error}
                </div>
              )}

              <div>
                <label className="block text-xs font-semibold text-slate-700">Contractor Name *</label>
                <input
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder="e.g. Maa Tarini Labour Supply"
                  className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-[#EA580C] focus:outline-none"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-700">Phone Number *</label>
                <input
                  type="tel"
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                  placeholder="10-digit mobile (e.g. 9861012345)"
                  className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-[#EA580C] focus:outline-none"
                />
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-semibold text-slate-700">Active Workers</label>
                  <input
                    type="number"
                    min="0"
                    value={activeWorkers}
                    onChange={(e) => setActiveWorkers(e.target.value)}
                    className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-[#EA580C] focus:outline-none"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-slate-700">Work Payable (₹)</label>
                  <input
                    type="number"
                    min="0"
                    step="1"
                    value={workPayableRupees}
                    onChange={(e) => setWorkPayableRupees(e.target.value)}
                    className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-[#EA580C] focus:outline-none"
                  />
                </div>
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-semibold text-slate-700">Bill Period</label>
                  <input
                    type="text"
                    value={lastBillPeriod}
                    onChange={(e) => setLastBillPeriod(e.target.value)}
                    className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-[#EA580C] focus:outline-none"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-slate-700">Initial Status</label>
                  <select
                    value={lastBillStatus}
                    onChange={(e) =>
                      setLastBillStatus(e.target.value as ContractorAccount['lastBillStatus'])
                    }
                    className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm focus:border-[#EA580C] focus:outline-none"
                  >
                    <option value="DRAFT">DRAFT</option>
                    <option value="SUBMITTED">SUBMITTED</option>
                    <option value="APPROVED">APPROVED</option>
                    <option value="PAID">PAID</option>
                  </select>
                </div>
              </div>

              <div className="flex justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setModalOpen(false)}
                  className="rounded-lg border border-slate-300 px-4 py-2 text-sm font-medium text-slate-700 hover:bg-slate-50"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="rounded-lg bg-[#EA580C] px-4 py-2 text-sm font-semibold text-white hover:bg-[#C2410C]"
                >
                  Save Contractor
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
