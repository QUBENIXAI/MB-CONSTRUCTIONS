'use client';

import React, { useState } from 'react';
import { Upload, CheckCircle2 } from 'lucide-react';

export default function ImportsPage() {
  const [fileName, setFileName] = useState<string>('Staff Attendance details 26-27.xlsx');
  const [step, setStep] = useState<'UPLOAD' | 'MAP' | 'COMMITTED'>('UPLOAD');

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Excel Data Import Wizard</h1>
        <p className="text-sm text-slate-500">Import historical `.xlsx` attendance sheets and contractor ledgers with reconciliation</p>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
        {step === 'UPLOAD' && (
          <div className="space-y-4">
            <label className="flex cursor-pointer flex-col items-center justify-center rounded-xl border-2 border-dashed border-slate-300 bg-slate-50 p-8 text-center hover:border-orange-500">
              <Upload className="h-8 w-8 text-orange-600" />
              <span className="mt-2 text-sm font-semibold text-slate-900">Select `.xlsx` workbook</span>
              <span className="mt-1 text-xs text-slate-500">Selected: {fileName}</span>
              <input
                type="file"
                accept=".xlsx,.xls"
                className="hidden"
                onChange={(e) => {
                  const f = e.target.files?.[0];
                  if (f) setFileName(f.name);
                }}
              />
            </label>
            <button
              type="button"
              onClick={() => setStep('MAP')}
              className="rounded-lg bg-[#EA580C] px-4 py-2 text-sm font-semibold text-white hover:bg-[#C2410C]"
            >
              Parse Workbook & Preview Mapping
            </button>
          </div>
        )}

        {step === 'MAP' && (
          <div className="space-y-4 text-sm">
            <h2 className="text-base font-semibold text-slate-900">Reconciliation Preview — {fileName}</h2>
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
              <div className="rounded-lg bg-slate-50 p-3">
                <p className="text-xs text-slate-500">Sheets Found</p>
                <p className="text-lg font-bold">4</p>
              </div>
              <div className="rounded-lg bg-slate-50 p-3">
                <p className="text-xs text-slate-500">Workers Matched</p>
                <p className="text-lg font-bold">62 / 64</p>
              </div>
              <div className="rounded-lg bg-amber-50 p-3">
                <p className="text-xs text-amber-800">Unmatched Names</p>
                <p className="text-lg font-bold text-amber-900">2 (Auto-create ready)</p>
              </div>
            </div>
            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => setStep('COMMITTED')}
                className="rounded-lg bg-[#EA580C] px-4 py-2 font-semibold text-white hover:bg-[#C2410C]"
              >
                Commit Import
              </button>
              <button
                type="button"
                onClick={() => setStep('UPLOAD')}
                className="rounded-lg border border-slate-300 px-4 py-2 font-medium text-slate-700"
              >
                Back
              </button>
            </div>
          </div>
        )}

        {step === 'COMMITTED' && (
          <div className="flex items-center gap-3 text-emerald-700">
            <CheckCircle2 className="h-6 w-6" />
            <div>
              <p className="font-semibold">Import committed successfully</p>
              <p className="text-xs text-slate-600">All reconciled worker-days and wages have been recorded.</p>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
