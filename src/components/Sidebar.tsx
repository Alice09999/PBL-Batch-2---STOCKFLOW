import React from 'react';
import {
  ArrowLeftRight,
  BarChart2,
  Boxes,
  Building2,
  ClipboardCheck,
  CreditCard,
  FileSpreadsheet,
  LayoutDashboard,
  LogOut,
  Package,
  RotateCcw,
  ShoppingBag,
  ShoppingCart,
  Truck,
  Users,
  Warehouse,
  X,
} from 'lucide-react';
import { MODULES } from '../data/mockData';
import { ModuleId, UserAccount, UserRole } from '../types/stockflow';

interface SidebarProps {
  currentUser: UserAccount;
  activeModule: ModuleId;
  onSelectModule: (moduleId: ModuleId) => void;
  onLogout: () => void;
  mobileOpen: boolean;
  onCloseMobile: () => void;
}

const MODULE_ICONS: Record<ModuleId, React.ComponentType<{ className?: string }>> = {
  dashboard: LayoutDashboard,
  produk: Package,
  supplier: Building2,
  pelanggan: Users,
  gudang: Warehouse,
  pembelian: ShoppingBag,
  penerimaan: ClipboardCheck,
  penjualan: ShoppingCart,
  pengiriman: Truck,
  persediaan: Boxes,
  transfer_gudang: ArrowLeftRight,
  retur: RotateCcw,
  pembayaran: CreditCard,
  laporan: FileSpreadsheet,
};

const GROUPS: Array<
  'Utama' | 'Data Master' | 'Transaksi & Logistik' | 'Persediaan & Retur' | 'Keuangan & Analitik'
> = ['Utama', 'Data Master', 'Transaksi & Logistik', 'Persediaan & Retur', 'Keuangan & Analitik'];

export const Sidebar: React.FC<SidebarProps> = ({
  currentUser,
  activeModule,
  onSelectModule,
  onLogout,
  mobileOpen,
  onCloseMobile,
}) => {
  const renderNavContent = () => (
    <div className="flex h-full flex-col bg-slate-900 text-slate-200">
      {/* Brand Header */}
      <div className="flex items-center justify-between px-5 h-16 border-b border-slate-800 shrink-0">
        <button
          type="button"
          onClick={() => {
            onSelectModule('dashboard');
            onCloseMobile();
          }}
          className="flex items-center gap-2.5 text-left focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500 rounded-md"
        >
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-blue-600 text-white shrink-0">
            <BarChart2 className="h-4 w-4" aria-hidden="true" />
          </div>
          <div className="min-w-0">
            <span className="font-display text-base font-bold tracking-tight text-white block leading-none">
              StockFlow
            </span>
            <span className="text-[11px] text-slate-400 block mt-1 truncate">
              PT Nusantara Niaga
            </span>
          </div>
        </button>

        <button
          type="button"
          onClick={onCloseMobile}
          aria-label="Tutup menu navigasi"
          className="lg:hidden flex h-8 w-8 items-center justify-center rounded-md text-slate-400 hover:bg-slate-800 hover:text-white"
        >
          <X className="h-4 w-4" aria-hidden="true" />
        </button>
      </div>

      {/* Navigation Groups */}
      <nav aria-label="Menu Modul StockFlow" className="flex-1 overflow-y-auto px-3 py-4 space-y-5">
        {GROUPS.map((group) => {
          const items = MODULES.filter(
            (m) => m.group === group && m.accessByRole[currentUser.role] !== 'none'
          );
          if (items.length === 0) return null;

          return (
            <div key={group} className="space-y-1">
              <p className="px-3 text-[11px] font-medium text-slate-400 tracking-wide">
                {group}
              </p>
              <ul className="space-y-0.5">
                {items.map((mod) => {
                  const Icon = MODULE_ICONS[mod.id];
                  const isActive = activeModule === mod.id;

                  return (
                    <li key={mod.id}>
                      <button
                        type="button"
                        onClick={() => {
                          onSelectModule(mod.id);
                          onCloseMobile();
                        }}
                        className={`w-full flex items-center justify-between gap-2 rounded-lg px-3 py-2 text-sm transition-colors whitespace-nowrap focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500 ${
                          isActive
                            ? 'bg-blue-600 text-white font-semibold'
                            : 'text-slate-300 hover:bg-slate-800 hover:text-white'
                        }`}
                      >
                        <span className="flex items-center gap-2.5 min-w-0">
                          <Icon
                            className={`h-4 w-4 shrink-0 ${
                              isActive ? 'text-white' : 'text-slate-400'
                            }`}
                            aria-hidden="true"
                          />
                          <span className="truncate">
                            {currentUser.role === UserRole.SUPER_ADMIN && mod.id === 'produk'
                              ? 'Data Produk & Arsip'
                              : currentUser.role === UserRole.SUPER_ADMIN && mod.id === 'pembelian'
                              ? 'Persetujuan Bisnis'
                              : currentUser.role === UserRole.SUPER_ADMIN && mod.id === 'laporan'
                              ? 'Laporan Sistem'
                              : currentUser.role === UserRole.OWNER && mod.id === 'pembelian'
                              ? 'Persetujuan Bisnis'
                              : currentUser.role === UserRole.PURCHASING && mod.id === 'pembelian'
                              ? 'Purchase Order (PO)'
                              : currentUser.role === UserRole.PURCHASING && mod.id === 'pembayaran'
                              ? 'Tagihan Supplier'
                              : currentUser.role === UserRole.SALES && mod.id === 'retur'
                              ? 'Retur Pelanggan'
                              : currentUser.role === UserRole.SALES && mod.id === 'pembayaran'
                              ? 'Piutang Pelanggan'
                              : currentUser.role === UserRole.FINANCE && mod.id === 'retur'
                              ? 'Persetujuan Retur'
                              : currentUser.role === UserRole.FINANCE && mod.id === 'laporan'
                              ? 'Laporan Keuangan'
                              : currentUser.role === UserRole.ADMIN_GUDANG && mod.id === 'penerimaan'
                              ? 'Penerimaan & Pengiriman'
                              : currentUser.role === UserRole.ADMIN_GUDANG && mod.id === 'persediaan'
                              ? 'Stock Opname'
                              : currentUser.role === UserRole.ADMIN_GUDANG && mod.id === 'transfer_gudang'
                              ? 'Transfer & Retur'
                              : mod.label}
                          </span>
                        </span>

                        {mod.phase === 2 ? (
                          <span className="font-mono text-[10px] text-slate-500 shrink-0">
                            Tahap 2
                          </span>
                        ) : null}
                      </button>
                    </li>
                  );
                })}
              </ul>
            </div>
          );
        })}
      </nav>

      {/* Bottom User Profile */}
      <div className="border-t border-slate-800 p-3 space-y-2.5 shrink-0">
        <div className="flex items-center justify-between gap-2 px-2 py-1.5">
          <div className="flex items-center gap-2.5 min-w-0">
            <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-md bg-slate-800 text-xs font-semibold text-white border border-slate-700">
              {currentUser.initials}
            </div>
            <div className="min-w-0">
              <p className="text-xs font-semibold text-white truncate">{currentUser.name}</p>
              <p className="text-[11px] text-slate-400 truncate">{currentUser.roleLabel}</p>
            </div>
          </div>

          <button
            type="button"
            onClick={onLogout}
            title="Keluar dari StockFlow"
            aria-label="Keluar dari StockFlow"
            className="flex h-8 w-8 shrink-0 items-center justify-center rounded-md text-slate-400 hover:bg-slate-800 hover:text-rose-300 transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500"
          >
            <LogOut className="h-4 w-4" aria-hidden="true" />
          </button>
        </div>
      </div>
    </div>
  );

  return (
    <>
      {/* Desktop Fixed Sidebar */}
      <aside className="hidden lg:fixed lg:inset-y-0 lg:left-0 lg:z-30 lg:block lg:w-64 border-r border-slate-800">
        {renderNavContent()}
      </aside>

      {/* Mobile Drawer */}
      {mobileOpen && (
        <div className="fixed inset-0 z-50 lg:hidden flex">
          <div
            onClick={onCloseMobile}
            className="fixed inset-0 bg-slate-950/60 backdrop-blur-xs"
            aria-hidden="true"
          />
          <div className="relative z-10 w-72 max-w-[85vw] h-full shadow-xl">
            {renderNavContent()}
          </div>
        </div>
      )}
    </>
  );
};
