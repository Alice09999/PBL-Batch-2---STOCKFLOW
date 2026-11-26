import React from 'react';
import { ChevronRight, LogOut, Menu, UserCheck } from 'lucide-react';
import { MODULES, USER_ACCOUNTS } from '../data/mockData';
import { ModuleId, UserAccount, UserRole } from '../types/stockflow';

interface HeaderBarProps {
  currentUser: UserAccount;
  activeModule: ModuleId;
  onOpenMobileMenu: () => void;
  onSwitchRole: (role: UserRole) => void;
  onLogout: () => void;
}

export const HeaderBar: React.FC<HeaderBarProps> = ({
  currentUser,
  activeModule,
  onOpenMobileMenu,
  onSwitchRole,
  onLogout,
}) => {
  const currentModule = MODULES.find((m) => m.id === activeModule) ?? MODULES[0];

  return (
    <header className="sticky top-0 z-20 h-16 bg-white border-b border-slate-200 px-4 sm:px-6 lg:px-8 flex items-center justify-between gap-4">
      {/* Left: Mobile Trigger + Breadcrumb */}
      <div className="flex items-center gap-3 min-w-0">
        <button
          type="button"
          onClick={onOpenMobileMenu}
          aria-label="Buka menu navigasi"
          className="lg:hidden flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border border-slate-200 text-slate-700 hover:bg-slate-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-600"
        >
          <Menu className="h-4 w-4" aria-hidden="true" />
        </button>

        <nav aria-label="Breadcrumb" className="flex items-center gap-1.5 text-sm min-w-0">
          <span className="font-medium text-slate-500 whitespace-nowrap hidden sm:inline">
            StockFlow
          </span>
          <ChevronRight className="h-4 w-4 text-slate-400 shrink-0 hidden sm:inline" aria-hidden="true" />
          <span className="font-display font-semibold text-slate-900 truncate">
            {currentModule.label}
          </span>
        </nav>
      </div>

      {/* Right: Role Switcher + Sign Out */}
      <div className="flex items-center gap-3 shrink-0">
        <div className="flex items-center gap-2">
          <UserCheck className="h-4 w-4 text-slate-400 hidden md:block" aria-hidden="true" />
          <label htmlFor="header-role-switch" className="sr-only">
            Ganti peran pengguna aktif
          </label>
          <select
            id="header-role-switch"
            value={currentUser.role}
            onChange={(e) => onSwitchRole(e.target.value as UserRole)}
            className="h-9 rounded-lg border border-slate-200 bg-slate-50 px-3 text-xs sm:text-sm font-medium text-slate-800 focus:border-blue-600 focus:bg-white focus:outline-none focus:ring-2 focus:ring-blue-600/15"
          >
            {USER_ACCOUNTS.map((acc) => (
              <option key={acc.id} value={acc.role}>
                Peran: {acc.roleLabel}
              </option>
            ))}
          </select>
        </div>

        <button
          type="button"
          onClick={onLogout}
          className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 text-xs sm:text-sm font-medium text-slate-700 hover:bg-slate-50 hover:text-slate-900 transition-colors whitespace-nowrap shrink-0 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-600"
        >
          <LogOut className="h-3.5 w-3.5" aria-hidden="true" />
          <span className="hidden sm:inline">Keluar</span>
        </button>
      </div>
    </header>
  );
};
