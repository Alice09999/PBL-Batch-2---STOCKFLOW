import React from 'react';
import { ArrowLeft, CheckCircle2, Eye, Lock, ShieldCheck } from 'lucide-react';
import { MODULES, USER_ACCOUNTS } from '../data/mockData';
import { AccessLevel, ModuleId, UserAccount } from '../types/stockflow';

interface PhaseTwoPreviewProps {
  moduleId: ModuleId;
  currentUser: UserAccount;
  onBackToDashboard: () => void;
  onOpenRoleMatrix: () => void;
}

const ACCESS_DETAILS: Record<
  AccessLevel,
  { title: string; summary: string; colorClass: string }
> = {
  full: {
    title: 'Akses Penuh (Buat, Ubah, Proses & Ekspor)',
    summary:
      'Peran Anda memiliki wewenang operasional penuh pada modul ini termasuk persetujuan dan pembaruan transaksi.',
    colorClass: 'text-emerald-700',
  },
  view: {
    title: 'Akses Pantau (Hanya Baca & Laporan)',
    summary:
      'Peran Anda dapat meninjau data, memeriksa status dokumen, serta mengekspor ringkasan tanpa mengubah entri operasional.',
    colorClass: 'text-blue-700',
  },
  none: {
    title: 'Akses Dibatasi untuk Peran Ini',
    summary:
      'Sesuai pemisahan tugas RBAC StockFlow, modul ini dikelola oleh departemen lain dan tidak dapat diakses langsung oleh peran Anda.',
    colorClass: 'text-rose-700',
  },
};

export const PhaseTwoPreview: React.FC<PhaseTwoPreviewProps> = ({
  moduleId,
  currentUser,
  onBackToDashboard,
  onOpenRoleMatrix,
}) => {
  const mod = MODULES.find((m) => m.id === moduleId) ?? MODULES[1];
  const userAccess = mod.accessByRole[currentUser.role];
  const accessDetail = ACCESS_DETAILS[userAccess];

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      {/* Top Return Action */}
      <div>
        <button
          type="button"
          onClick={onBackToDashboard}
          className="inline-flex items-center gap-2 text-sm font-medium text-slate-600 hover:text-slate-900 transition-colors"
        >
          <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          <span>Kembali ke Dashboard Analitik</span>
        </button>
      </div>

      {/* Main Module Overview Card */}
      <section className="bg-white border border-slate-200 rounded-xl p-6 sm:p-8 space-y-6">
        <div className="space-y-2 border-b border-slate-100 pb-5">
          <p className="text-xs font-medium text-slate-500">
            {mod.group} · Rencana Pengembangan Tahap 2
          </p>
          <h1 className="font-display text-2xl font-semibold tracking-tight text-slate-900">
            Modul {mod.label}
          </h1>
          <p className="text-sm leading-relaxed text-slate-600 max-w-2xl">{mod.description}</p>
        </div>

        {/* User RBAC Status for This Module */}
        <div className="rounded-lg border border-slate-200 bg-slate-50 p-4 sm:p-5 space-y-2">
          <div className="flex items-center gap-2">
            {userAccess === 'full' ? (
              <CheckCircle2 className="h-4 w-4 text-emerald-700 shrink-0" aria-hidden="true" />
            ) : userAccess === 'view' ? (
              <Eye className="h-4 w-4 text-blue-700 shrink-0" aria-hidden="true" />
            ) : (
              <Lock className="h-4 w-4 text-rose-700 shrink-0" aria-hidden="true" />
            )}
            <span className={`text-sm font-semibold ${accessDetail.colorClass}`}>
              Hak Akses {currentUser.roleLabel}: {accessDetail.title}
            </span>
          </div>
          <p className="text-sm text-slate-600">{accessDetail.summary}</p>
        </div>

        {/* Planned Operational Capabilities */}
        <div className="space-y-3">
          <h2 className="font-display text-sm font-semibold text-slate-900">
            Cakupan Alur Kerja yang Disiapkan
          </h2>
          <ul className="space-y-2.5">
            {mod.plannedFeatures.map((feat, idx) => (
              <li key={feat} className="flex items-start gap-3 text-sm text-slate-700">
                <span className="font-mono text-xs font-semibold text-slate-400 mt-0.5 tabular-nums">
                  0{idx + 1}.
                </span>
                <span>{feat}</span>
              </li>
            ))}
          </ul>
        </div>

        {/* Role Comparison Strip */}
        <div className="border-t border-slate-100 pt-5 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <h3 className="text-xs font-semibold text-slate-700">
              Otorisasi Lintas Peran pada Modul {mod.label}
            </h3>
            <button
              type="button"
              onClick={onOpenRoleMatrix}
              className="inline-flex items-center gap-1.5 text-xs font-medium text-blue-700 hover:text-blue-800 hover:underline"
            >
              <ShieldCheck className="h-3.5 w-3.5" aria-hidden="true" />
              <span>Lihat Matriks Lengkap</span>
            </button>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-3 gap-2.5">
            {USER_ACCOUNTS.map((acc) => {
              const roleAccess = mod.accessByRole[acc.role];
              const isMe = acc.role === currentUser.role;
              return (
                <div
                  key={acc.role}
                  className={`rounded-lg border px-3 py-2.5 text-xs ${
                    isMe ? 'border-blue-600 bg-blue-50/50' : 'border-slate-200 bg-white'
                  }`}
                >
                  <p className="font-semibold text-slate-900">{acc.roleLabel}</p>
                  <p
                    className={`mt-0.5 font-medium ${
                      roleAccess === 'full'
                        ? 'text-emerald-700'
                        : roleAccess === 'view'
                        ? 'text-blue-700'
                        : 'text-slate-400'
                    }`}
                  >
                    {roleAccess === 'full'
                      ? 'Akses Penuh'
                      : roleAccess === 'view'
                      ? 'Hanya Lihat'
                      : 'Tidak Diizinkan'}
                  </p>
                </div>
              );
            })}
          </div>
        </div>

        <div className="pt-2 flex flex-wrap items-center justify-between gap-3 border-t border-slate-100">
          <p className="text-xs text-slate-500">
            Tahap pertama memprioritaskan sistem login RBAC dan Dashboard Analitik sebelum aktivasi modul transaksi penuh.
          </p>
          <button
            type="button"
            onClick={onBackToDashboard}
            className="rounded-lg bg-blue-700 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-800 transition-colors whitespace-nowrap"
          >
            Buka Dashboard Analitik
          </button>
        </div>
      </section>
    </div>
  );
};
