'use client';

import React, { useState } from 'react';
import { Save } from 'lucide-react';

export default function SettingsPage() {
  const [companyName, setCompanyName] = useState('MB Constructions');
  const [geofenceM, setGeofenceM] = useState('150');
  const [gpsMaxM, setGpsMaxM] = useState('50');
  const [faceThreshold, setFaceThreshold] = useState('0.82');
  const [pettyCashLimit, setPettyCashLimit] = useState('5000');
  const [saved, setSaved] = useState(false);

  function handleSave(e: React.FormEvent) {
    e.preventDefault();
    setSaved(true);
    setTimeout(() => setSaved(false), 2500);
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">System Settings</h1>
        <p className="text-sm text-slate-500">Company profile, geofence defaults, face match threshold, and flag rules</p>
      </div>

      <form onSubmit={handleSave} className="max-w-2xl space-y-4 rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="block text-xs font-medium text-slate-600">Company Name</label>
            <input
              type="text"
              value={companyName}
              onChange={(e) => setCompanyName(e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-600">Default Geofence Radius (m)</label>
            <input
              type="number"
              value={geofenceM}
              onChange={(e) => setGeofenceM(e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-600">Max GPS Accuracy Limit (m)</label>
            <input
              type="number"
              value={gpsMaxM}
              onChange={(e) => setGpsMaxM(e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-600">Face Match Threshold (0–1)</label>
            <input
              type="number"
              step="0.01"
              value={faceThreshold}
              onChange={(e) => setFaceThreshold(e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-600">Petty Cash Limit (₹)</label>
            <input
              type="number"
              value={pettyCashLimit}
              onChange={(e) => setPettyCashLimit(e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
        </div>

        <div className="flex items-center gap-3 pt-2">
          <button
            type="submit"
            className="inline-flex items-center gap-2 rounded-lg bg-[#EA580C] px-4 py-2 text-sm font-semibold text-white hover:bg-[#C2410C]"
          >
            <Save className="h-4 w-4" />
            Save Settings
          </button>
          {saved && <span className="text-xs font-medium text-emerald-700">Settings saved.</span>}
        </div>
      </form>
    </div>
  );
}
