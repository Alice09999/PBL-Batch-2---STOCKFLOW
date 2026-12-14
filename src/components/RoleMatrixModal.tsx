import React from 'react';
import { Check, Eye, Lock, X } from 'lucide-react';
import { MODULES, USER_ACCOUNTS } from '../data/mockData';
import { AccessLevel, UserRole } from '../types/stockflow';

interface RoleMatrixModalProps {
  open: boolean;
  currentRole: UserRole;
  onClose: () => void;
}

const ACCESS_LABEL: Record<AccessLevel, string> = {
  full: 'Penuh',
  view: 'Lihat',
  none: 'Terkunci',
};

const GOVERNANCE_ROWS: Array<{
  id: string;
  label: string;
  group: string;
  accessByRole: Record<UserRole, AccessLevel>;
}> = [
  {
    id: 'audit',
    label: 'Audit Trail (Hash-Chained)',
    group: 'Keamanan & Kepatuhan',
    accessByRole: {
      [UserRole.SUPER_ADMIN]: 'full',
      [UserRole.OWNER]: 'view',
      [UserRole.ADMIN_GUDANG]: 'none',
      [UserRole.PURCHASING]: 'none',
      [UserRole.SALES]: 'none',
      [UserRole.FINANCE]: 'view',
    },
  },
  {
    id: 'backup',
    label: 'Backup & Pemulihan Bencana',
    group: 'Keamanan & Kepatuhan',
    accessByRole: {
      [UserRole.SUPER_ADMIN]: 'full',
      [UserRole.OWNER]: 'view',
      [UserRole.ADMIN_GUDANG]: 'none',
      [UserRole.PURCHASING]: 'none',
      [UserRole.SALES]: 'none',
      [UserRole.FINANCE]: 'none',
    },
  },
];

export const RoleMatrixModal: React.FC<RoleMatrixModalProps> = ({
  open,
  currentRole,
  onClose,
}) => {
  if (!open) return null;

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="role-matrix-title"
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-slate-950/60 backdrop-blur-xs"
    >
      <div className="bg-white border border-slate-200 rounded-xl w-full max-w-5xl max-h-[88vh] flex flex-col overflow-hidden shadow-xl">
        {/* Header */}
        <div className="flex items-start justify-between gap-4 px-6 py-4 border-b border-slate-200">
          <div>
            <h2 id="role-matrix-title" className="font-display text-lg font-semibold text-slate-900">
              Matriks Hak Akses Pengguna StockFlow
            </h2>
            <p className="text-xs sm:text-sm text-slate-600 mt-0.5">
              Pemetaan otorisasi enam peran operasional terhadap seluruh 14 modul manajemen distribusi.
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="Tutup matriks hak akses"
            className="flex h-8 w-8 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100 hover:text-slate-800"
          >
            <X className="h-4 w-4" aria-hidden="true" />
          </button>
        </div>

        {/* Legend */}
        <div className="px-6 py-3 bg-slate-50 border-b border-slate-200 flex flex-wrap items-center gap-6 text-xs text-slate-600">
          <span className="inline-flex items-center gap-1.5">
            <Check className="h-3.5 w-3.5 text-emerald-700" aria-hidden="true" />
            <strong className="font-semibold text-slate-800">Penuh:</strong> Buat, ubah, proses, dan ekspor data
          </span>
          <span className="inline-flex items-center gap-1.5">
            <Eye className="h-3.5 w-3.5 text-blue-700" aria-hidden="true" />
            <strong className="font-semibold text-slate-800">Lihat:</strong> Pemantauan &amp; baca tanpa mengubah data
          </span>
          <span className="inline-flex items-center gap-1.5">
            <Lock className="h-3.5 w-3.5 text-slate-400" aria-hidden="true" />
            <strong className="font-semibold text-slate-800">Terkunci:</strong> Tidak tersedia untuk peran ini
          </span>
        </div>

        {/* Matrix Table */}
        <div className="flex-1 overflow-auto">
          <table className="w-full text-left border-collapse min-w-[760px]">
            <thead className="bg-white sticky top-0 z-10 border-b border-slate-200">
              <tr>
                <th className="py-3 px-6 text-xs font-semibold text-slate-700 bg-white">
                  Modul Aplikasi
                </th>
                {USER_ACCOUNTS.map((acc) => {
                  const isCurrent = acc.role === currentRole;
                  return (
                    <th
                      key={acc.role}
                      className={`py-3 px-3 text-center text-xs font-semibold whitespace-nowrap ${
                        isCurrent ? 'bg-blue-50 text-blue-800' : 'bg-white text-slate-700'
                      }`}
                    >
                      <div>{acc.roleLabel}</div>
                      {isCurrent && (
                        <div className="text-[10px] font-medium text-blue-700 mt-0.5">
                          Peran Aktif
                        </div>
                      )}
                    </th>
                  );
                })}
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100 text-xs">
              {MODULES.map((mod) => (
                <tr key={mod.id} className="hover:bg-slate-50/70">
                  <td className="py-2.5 px-6">
                    <div className="font-medium text-slate-900">{mod.label}</div>
                    <div className="text-[11px] text-slate-500">
                      {mod.group} · {mod.phase === 1 ? 'Aktif Tahap 1' : 'Tahap 2'}
                    </div>
                  </td>
                  {USER_ACCOUNTS.map((acc) => {
                    const access = mod.accessByRole[acc.role];
                    const isCurrent = acc.role === currentRole;
                    return (
                      <td
                        key={acc.role}
                        className={`py-2.5 px-3 text-center ${isCurrent ? 'bg-blue-50/35' : ''}`}
                      >
                        <span
                          className={`inline-flex items-center justify-center gap-1 font-medium ${
                            access === 'full'
                              ? 'text-emerald-700'
                              : access === 'view'
                              ? 'text-blue-700'
                              : 'text-slate-400'
                          }`}
                        >
                          {access === 'full' ? (
                            <Check className="h-3.5 w-3.5" aria-hidden="true" />
                          ) : access === 'view' ? (
                            <Eye className="h-3.5 w-3.5" aria-hidden="true" />
                          ) : (
                            <Lock className="h-3.5 w-3.5" aria-hidden="true" />
                          )}
                          <span>{ACCESS_LABEL[access]}</span>
                        </span>
                      </td>
                    );
                  })}
                </tr>
              ))}
              {GOVERNANCE_ROWS.map((gov) => (
                <tr key={gov.id} className="bg-slate-50/40 hover:bg-slate-50">
                  <td className="py-2.5 px-6">
                    <div className="font-medium text-slate-900">{gov.label}</div>
                    <div className="text-[11px] text-slate-500">{gov.group} · Aktif</div>
                  </td>
                  {USER_ACCOUNTS.map((acc) => {
                    const access = gov.accessByRole[acc.role];
                    const isCurrent = acc.role === currentRole;
                    return (
                      <td
                        key={acc.role}
                        className={`py-2.5 px-3 text-center ${isCurrent ? 'bg-blue-50/35' : ''}`}
                      >
                        <span
                          className={`inline-flex items-center justify-center gap-1 font-medium ${
                            access === 'full'
                              ? 'text-emerald-700'
                              : access === 'view'
                              ? 'text-blue-700'
                              : 'text-slate-400'
                          }`}
                        >
                          {access === 'full' ? (
                            <Check className="h-3.5 w-3.5" aria-hidden="true" />
                          ) : access === 'view' ? (
                            <Eye className="h-3.5 w-3.5" aria-hidden="true" />
                          ) : (
                            <Lock className="h-3.5 w-3.5" aria-hidden="true" />
                          )}
                          <span>{ACCESS_LABEL[access]}</span>
                        </span>
                      </td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Footer */}
        <div className="px-6 py-3.5 border-t border-slate-200 bg-slate-50 flex justify-end">
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg bg-slate-900 px-4 py-2 text-xs font-semibold text-white hover:bg-slate-800 transition-colors"
          >
            Tutup Matriks
          </button>
        </div>
      </div>
    </div>
  );
};
