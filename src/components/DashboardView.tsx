import React, { useEffect, useMemo, useState } from 'react';
import {
  AlertTriangle,
  ArrowUpRight,
  Boxes,
  CheckCircle2,
  Clock,
  CreditCard,
  DatabaseBackup,
  Package,
  RotateCcw,
  ShieldCheck,
  ShoppingBag,
  ShoppingCart,
} from 'lucide-react';
import {
  formatNumber,
  formatRupiah,
  getCategoryMetrics,
  getDashboardSummary,
  getTrendSeries,
  WAREHOUSE_METRICS,
  WAREHOUSE_OPTIONS,
} from '../data/mockData';
import { api, ApiProduct } from '../lib/api';
import {
  PeriodRange,
  UserAccount,
  UserRole,
  WarehouseId,
  WarehouseMetric,
} from '../types/stockflow';
import {
  CategoryBreakdownChart,
  SalesPurchaseTrendChart,
  WarehouseCapacityChart,
} from './AnalyticsCharts';

interface DashboardViewProps {
  currentUser: UserAccount;
}

const PERIOD_OPTIONS: { id: PeriodRange; label: string }[] = [
  { id: '7d', label: '7 Hari' },
  { id: '30d', label: '30 Hari' },
  { id: '6m', label: '6 Bulan' },
  { id: '1y', label: '1 Tahun' },
];

export const DashboardView: React.FC<DashboardViewProps> = ({ currentUser }) => {
  const isWarehouseAdmin = currentUser.role === UserRole.ADMIN_GUDANG;
  const isPurchasing = currentUser.role === UserRole.PURCHASING;
  const isSales = currentUser.role === UserRole.SALES;
  const isFinance = currentUser.role === UserRole.FINANCE;
  const isSuperAdmin = currentUser.role === UserRole.SUPER_ADMIN;
  const [selectedWarehouse, setSelectedWarehouse] = useState<WarehouseId>('all');
  const [selectedPeriod, setSelectedPeriod] = useState<PeriodRange>('30d');
  const [liveSummary, setLiveSummary] = useState<Awaited<ReturnType<typeof api.getDashboardSummary>> | null>(null);
  const [lowStockProducts, setLowStockProducts] = useState<ApiProduct[]>([]);
  const [readyProducts, setReadyProducts] = useState<ApiProduct[]>([]);

  useEffect(() => {
    let cancelled = false;
    api
      .getDashboardSummary(selectedWarehouse)
      .then((data) => {
        if (!cancelled) setLiveSummary(data);
      })
      .catch(() => {
        // Fallback to local summary if offline
      });

    if (isPurchasing) {
      api
        .getProducts(
          new URLSearchParams({
            low_stock: '1',
            per_page: '8',
            warehouse_id: selectedWarehouse,
          })
        )
        .then((res) => {
          if (!cancelled) setLowStockProducts(res.data);
        })
        .catch(() => {});
    }

    if (isSales) {
      api
        .getProducts(
          new URLSearchParams({
            per_page: '6',
            warehouse_id: selectedWarehouse,
          })
        )
        .then((res) => {
          if (!cancelled) setReadyProducts(res.data);
        })
        .catch(() => {});
    }

    return () => {
      cancelled = true;
    };
  }, [selectedWarehouse, isPurchasing, isSales]);

  const summary = useMemo(
    () => getDashboardSummary(selectedWarehouse, selectedPeriod),
    [selectedWarehouse, selectedPeriod]
  );

  const liveWarehouses: WarehouseMetric[] = useMemo(() => {
    if (!liveSummary?.warehouses?.length) return WAREHOUSE_METRICS;
    return liveSummary.warehouses.map((w) => {
      const base = WAREHOUSE_METRICS.find((m) => m.id === w.id);
      const totalUnits = Number(w.total_units);
      const cap = Math.max(1, Number(w.capacity_units));
      return {
        id: w.id as Exclude<WarehouseId, 'all'>,
        name: w.name,
        city: w.city,
        skuCount: Number(w.sku_count),
        totalUnits,
        stockValue: Number(w.stock_value),
        capacityPercent: Math.min(100, Math.round((totalUnits / cap) * 100)),
        lowStockCount: base?.lowStockCount ?? 0,
        pendingInbound: base?.pendingInbound ?? 0,
        pendingOutbound: base?.pendingOutbound ?? 0,
      };
    });
  }, [liveSummary]);

  const trendSeries = useMemo(
    () => getTrendSeries(selectedWarehouse, selectedPeriod),
    [selectedWarehouse, selectedPeriod]
  );

  const categoryMetrics = useMemo(
    () => getCategoryMetrics(selectedWarehouse, selectedPeriod),
    [selectedWarehouse, selectedPeriod]
  );

  const currentWarehouseLabel =
    WAREHOUSE_OPTIONS.find((w) => w.id === selectedWarehouse)?.label ?? 'Semua Gudang';
  const currentPeriodLabel =
    PERIOD_OPTIONS.find((p) => p.id === selectedPeriod)?.label ?? '30 Hari';

  return (
    <div className="space-y-6">
      {/* Header & Filter Toolbar */}
      <section className="flex flex-col xl:flex-row xl:items-end justify-between gap-4">
        <div className="space-y-1">
          <p className="text-xs font-medium text-slate-500">
            {currentUser.roleLabel} · {currentUser.department} · {currentWarehouseLabel}
          </p>
          <h1 className="font-display text-2xl font-semibold tracking-tight text-slate-900">
            {isWarehouseAdmin
              ? 'Dashboard Operasional Gudang'
              : isPurchasing
              ? 'Dashboard Pengadaan & Supplier'
              : isSales
              ? 'Dashboard Penjualan & Pelanggan'
              : isFinance
              ? 'Dashboard Keuangan & Akuntansi'
              : isSuperAdmin
              ? 'Dashboard Sistem & Tata Kelola TI'
              : 'Dashboard Analitik Distribusi & Persediaan'}
          </h1>
          <p className="text-sm text-slate-600 max-w-2xl">
            {isWarehouseAdmin
              ? 'Pantau ketersediaan stok fisik, item menipis, antrean transfer/retur, dan kapasitas hub gudang.'
              : isPurchasing
              ? 'Pantau SKU prioritas restock, status persetujuan Purchase Order (PO), dan posisi hutang supplier.'
              : isSales
              ? 'Pantau pencapaian omzet penjualan, ketersediaan stok siap jual, piutang pelanggan, dan klaim retur.'
              : isFinance
              ? 'Pantau posisi piutang (AR), hutang supplier (AP), faktur jatuh tempo, dan tren arus kas distribusi.'
              : isSuperAdmin
              ? 'Pantau kesehatan sistem, antrean persetujuan lintas modul, integritas jejak audit, dan kesiapan backup.'
              : 'Ringkasan metrik utama, tren omzet vs pengadaan, kontribusi kategori, dan utilisasi kapasitas gudang.'}
          </p>
        </div>

        {/* Interactive Filters */}
        <div className="flex flex-wrap items-center gap-2.5 shrink-0">
          <div>
            <label htmlFor="filter-warehouse" className="sr-only">
              Filter Gudang
            </label>
            <select
              id="filter-warehouse"
              value={selectedWarehouse}
              onChange={(e) => setSelectedWarehouse(e.target.value as WarehouseId)}
              className="h-9 rounded-lg border border-slate-200 bg-white px-3 text-xs sm:text-sm font-medium text-slate-800 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/15"
            >
              {WAREHOUSE_OPTIONS.map((wh) => (
                <option key={wh.id} value={wh.id}>
                  {wh.label}
                </option>
              ))}
            </select>
          </div>

          {!isWarehouseAdmin && !isPurchasing && !isSuperAdmin && (
            <div
              role="group"
              aria-label="Filter rentang periode"
              className="inline-flex items-center rounded-lg bg-slate-200/70 p-1"
            >
              {PERIOD_OPTIONS.map((opt) => {
                const active = selectedPeriod === opt.id;
                return (
                  <button
                    key={opt.id}
                    type="button"
                    onClick={() => setSelectedPeriod(opt.id)}
                    className={`rounded-md px-2.5 py-1 text-xs font-medium transition-colors whitespace-nowrap ${
                      active
                        ? 'bg-white text-slate-900 shadow-xs'
                        : 'text-slate-600 hover:text-slate-900'
                    }`}
                  >
                    {opt.label}
                  </button>
                );
              })}
            </div>
          )}
        </div>
      </section>

      {/* Primary 4 Summary KPI Cards (Synced with PostgreSQL) */}
      {isWarehouseAdmin ? (
        <section aria-label="Ringkasan Stok Gudang" className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Total SKU Aktif</span>
              <Package className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatNumber(liveSummary?.total_sku ?? summary.totalProduk)} SKU
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Terdaftar pada {selectedWarehouse === 'all' ? '4 hub gudang' : currentWarehouseLabel}
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Total Unit Stok Fisik</span>
              <Boxes className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatNumber(liveSummary?.total_units ?? summary.totalStokUnit)} Unit
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Siap disalurkan &amp; dipantau per rak
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Stok Menipis / Kritis</span>
              <AlertTriangle className="h-4 w-4 text-amber-500" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-amber-700 tabular-nums">
              {liveSummary?.low_stock_count ?? summary.stokMenipisCount} SKU
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Di bawah batas minimum stok gudang
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Transfer &amp; Retur</span>
              <Clock className="h-4 w-4 text-blue-600" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
                {liveSummary?.warehouse_approvals?.pending_approval ?? 0} Menunggu
              </p>
              <span className="inline-flex items-center gap-1 text-xs font-medium text-emerald-700 tabular-nums">
                <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                {liveSummary?.warehouse_approvals?.approved ?? 0} Selesai
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Mutasi antar cabang &amp; klaim retur
            </p>
          </article>
        </section>
      ) : isPurchasing ? (
        <section aria-label="Ringkasan Pengadaan" className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Total SKU Terdaftar</span>
              <Package className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatNumber(liveSummary?.total_sku ?? summary.totalProduk)} SKU
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Katalog aktif lintas supplier
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Perlu Restock (Menipis)</span>
              <AlertTriangle className="h-4 w-4 text-amber-500" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-amber-700 tabular-nums">
              {liveSummary?.low_stock_count ?? summary.stokMenipisCount} SKU
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Prioritas pengajuan Purchase Order
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Purchase Order (PO)</span>
              <ShoppingBag className="h-4 w-4 text-blue-600" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
                {liveSummary?.po_approvals?.pending_approval ?? 0} Menunggu
              </p>
              <span className="inline-flex items-center gap-1 text-xs font-medium text-emerald-700 tabular-nums">
                <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                {liveSummary?.po_approvals?.approved ?? 0} Disetujui
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Status persetujuan pengadaan PO
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Hutang Supplier (AP)</span>
              <CreditCard className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatRupiah(liveSummary?.payable_outstanding ?? 0, true)}
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Tagihan pembelian belum lunas
            </p>
          </article>
        </section>
      ) : isSales ? (
        <section aria-label="Ringkasan Penjualan" className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">
                Total Penjualan ({currentPeriodLabel})
              </span>
              <ShoppingCart className="h-4 w-4 text-blue-600" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-blue-700 tabular-nums">
                {formatRupiah(summary.totalPenjualanRp, true)}
              </p>
              <span className="inline-flex items-center gap-0.5 text-xs font-medium text-emerald-700 tabular-nums">
                <ArrowUpRight className="h-3.5 w-3.5" aria-hidden="true" />+{summary.pertumbuhanPenjualan}%
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              {formatNumber(summary.jumlahSO)} transaksi Sales Order
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Produk Siap Jual</span>
              <Package className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatNumber(liveSummary?.total_sku ?? summary.totalProduk)} SKU
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              {formatNumber(liveSummary?.total_units ?? summary.totalStokUnit)} unit tersedia di gudang
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Piutang Pelanggan (AR)</span>
              <CreditCard className="h-4 w-4 text-amber-500" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatRupiah(liveSummary?.receivable_outstanding ?? 0, true)}
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Tagihan pelanggan belum lunas
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Klaim Retur Pelanggan</span>
              <RotateCcw className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
                {liveSummary?.retur_approvals?.pending_approval ?? 0} Menunggu
              </p>
              <span className="inline-flex items-center gap-1 text-xs font-medium text-emerald-700 tabular-nums">
                <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                {liveSummary?.retur_approvals?.approved ?? 0} Selesai
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Status pengajuan retur penjualan
            </p>
          </article>
        </section>
      ) : isFinance ? (
        <section aria-label="Ringkasan Keuangan" className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Piutang Belum Lunas (AR)</span>
              <CreditCard className="h-4 w-4 text-blue-600" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-blue-700 tabular-nums">
              {formatRupiah(liveSummary?.receivable_outstanding ?? 0, true)}
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Tagihan pelanggan aktif (PostgreSQL)
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Hutang Supplier (AP)</span>
              <ShoppingBag className="h-4 w-4 text-amber-500" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatRupiah(liveSummary?.payable_outstanding ?? 0, true)}
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Kewajiban pembayaran ke pemasok
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Faktur Jatuh Tempo (Overdue)</span>
              <AlertTriangle className="h-4 w-4 text-rose-500" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-rose-700 tabular-nums">
              {formatRupiah(liveSummary?.overdue_outstanding ?? 0, true)}
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Perlu penagihan / pelunasan segera
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Valuasi Aset Persediaan</span>
              <Boxes className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatRupiah(liveSummary?.total_stock_value ?? summary.nilaiStokRp, true)}
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Total nilai aset stok di 4 gudang
            </p>
          </article>
        </section>
      ) : isSuperAdmin ? (
        <section aria-label="Ringkasan Sistem TI" className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Data Master &amp; Gudang</span>
              <Package className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatNumber(liveSummary?.total_sku ?? summary.totalProduk)} SKU
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              {formatNumber(liveSummary?.total_units ?? summary.totalStokUnit)} unit pada 4 hub gudang
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Antrean Persetujuan</span>
              <Clock className="h-4 w-4 text-amber-500" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
                {liveSummary?.approvals.pending_approval ?? 0} Menunggu
              </p>
              <span className="inline-flex items-center gap-1 text-xs font-medium text-emerald-700 tabular-nums">
                <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                {liveSummary?.approvals.approved ?? 0} Selesai
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Lintas modul PO, Transfer, dan Retur
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Jejak Audit (Hash-Chained)</span>
              <ShieldCheck className="h-4 w-4 text-emerald-600" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-emerald-700 tabular-nums">
              {liveSummary?.audit_log_count ?? 0} Catatan
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Dilindungi trigger immutable PostgreSQL
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Snapshot Backup (DR)</span>
              <DatabaseBackup className="h-4 w-4 text-blue-600" aria-hidden="true" />
            </div>
            <p className="font-mono text-2xl font-bold text-blue-700 tabular-nums">
              {liveSummary?.backup_count ?? 0} File SQL
            </p>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              Backup PostgreSQL terverifikasi SHA-256
            </p>
          </article>
        </section>
      ) : (
        <section aria-label="Ringkasan Metrik Utama" className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Total Produk Aktif</span>
              <Package className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
                {formatNumber(liveSummary?.total_sku ?? summary.totalProduk)} SKU
              </p>
              <span className="inline-flex items-center gap-0.5 text-xs font-medium text-emerald-700 tabular-nums">
                PostgreSQL Live
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
              {summary.kategoriAktif} kategori produk grosir aktif
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">Total Stok Barang</span>
              <Boxes className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
                {formatNumber(liveSummary?.total_units ?? summary.totalStokUnit)}
              </p>
              <span className="text-xs font-medium text-amber-700 tabular-nums">
                {liveSummary?.low_stock_count ?? summary.stokMenipisCount} SKU menipis
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5 tabular-nums">
              Valuasi {formatRupiah(liveSummary?.total_stock_value ?? summary.nilaiStokRp, true)}
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">
                Antrean Persetujuan
              </span>
              <Clock className="h-4 w-4 text-amber-500" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
                {liveSummary?.approvals.pending_approval ?? 0} Menunggu
              </p>
              <span className="inline-flex items-center gap-1 text-xs font-medium text-emerald-700 tabular-nums">
                <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                {liveSummary?.approvals.approved ?? 0} Disetujui
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5 tabular-nums">
              Total {liveSummary?.audit_log_count ?? 0} jejak audit tercatat
            </p>
          </article>

          <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-medium text-slate-500">
                Total Penjualan ({currentPeriodLabel})
              </span>
              <ShoppingCart className="h-4 w-4 text-slate-400" aria-hidden="true" />
            </div>
            <div className="flex items-baseline justify-between gap-2">
              <p className="font-mono text-2xl font-bold text-blue-700 tabular-nums">
                {formatRupiah(summary.totalPenjualanRp, true)}
              </p>
              <span className="inline-flex items-center gap-0.5 text-xs font-medium text-emerald-700 tabular-nums">
                <ArrowUpRight className="h-3.5 w-3.5" aria-hidden="true" />+{summary.pertumbuhanPenjualan}%
              </span>
            </div>
            <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5 tabular-nums">
              {formatNumber(summary.jumlahSO)} transaksi Sales Order tercatat
            </p>
          </article>
        </section>
      )}

      {/* Analytical Charts (Only for Owner/Finance overview) */}
      {!isWarehouseAdmin && !isPurchasing && !isSales && !isSuperAdmin && (
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
          <div className="lg:col-span-8">
            <SalesPurchaseTrendChart data={trendSeries} periodLabel={currentPeriodLabel} />
          </div>
          <div className="lg:col-span-4">
            <CategoryBreakdownChart categories={categoryMetrics} />
          </div>
        </div>
      )}

      {/* Purchasing Priority Restock Table or Warehouse Capacity (Hidden for Finance) */}
      {isSales ? (
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
          <div className="lg:col-span-5">
            <CategoryBreakdownChart categories={categoryMetrics} />
          </div>
          <section className="lg:col-span-7 bg-white border border-slate-200 rounded-xl p-5 sm:p-6">
            <div className="flex items-center justify-between gap-2 pb-4 border-b border-slate-100">
              <div>
                <h2 className="font-display text-base font-semibold text-slate-900">
                  Katalog Produk Siap Jual (Live PostgreSQL)
                </h2>
                <p className="text-xs text-slate-500 mt-0.5">
                  Cek cepat stok tersedia &amp; harga grosir sebelum penawaran ke pelanggan
                </p>
              </div>
            </div>
            <div className="overflow-x-auto mt-3">
              <table className="w-full text-left text-xs border-collapse">
                <thead>
                  <tr className="border-b border-slate-200 text-slate-500">
                    <th className="py-2 px-3">SKU</th>
                    <th className="py-2 px-3">Produk</th>
                    <th className="py-2 px-3">Gudang</th>
                    <th className="py-2 px-3 text-right">Stok</th>
                    <th className="py-2 px-3 text-right">Harga</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {readyProducts.map((p) => (
                    <tr key={p.id} className="hover:bg-slate-50">
                      <td className="py-2.5 px-3 font-mono font-semibold text-slate-900">{p.sku}</td>
                      <td className="py-2.5 px-3 font-medium text-slate-900">{p.name}</td>
                      <td className="py-2.5 px-3 text-slate-600">{p.warehouse?.name ?? p.warehouse_id}</td>
                      <td className="py-2.5 px-3 text-right font-mono">
                        {p.stock_qty} {p.unit}
                      </td>
                      <td className="py-2.5 px-3 text-right font-mono font-semibold">
                        Rp {Number(p.unit_price).toLocaleString('id-ID')}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </section>
        </div>
      ) : isPurchasing ? (
        <section className="bg-white border border-slate-200 rounded-xl p-5 sm:p-6">
          <div className="flex items-center justify-between gap-2 pb-4 border-b border-slate-100">
            <div>
              <h2 className="font-display text-base font-semibold text-slate-900">
                Daftar SKU Prioritas Restock (Stok Menipis)
              </h2>
              <p className="text-xs text-slate-500 mt-0.5">
                Data langsung dari PostgreSQL · SKU di bawah batas minimum yang perlu segera dibuatkan PO
              </p>
            </div>
            <span className="font-mono text-xs font-semibold text-amber-700">
              {lowStockProducts.length} ditampilkan
            </span>
          </div>
          <div className="overflow-x-auto mt-3">
            <table className="w-full text-left text-xs border-collapse">
              <thead>
                <tr className="border-b border-slate-200 text-slate-500">
                  <th className="py-2 px-3">SKU</th>
                  <th className="py-2 px-3">Produk</th>
                  <th className="py-2 px-3">Supplier Utama</th>
                  <th className="py-2 px-3">Gudang</th>
                  <th className="py-2 px-3 text-right">Stok / Min</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {lowStockProducts.map((item) => (
                  <tr key={item.id} className="hover:bg-slate-50">
                    <td className="py-2.5 px-3 font-mono font-semibold text-slate-900">{item.sku}</td>
                    <td className="py-2.5 px-3 font-medium text-slate-900">{item.name}</td>
                    <td className="py-2.5 px-3 text-slate-600">{item.supplier_name ?? '-'}</td>
                    <td className="py-2.5 px-3 text-slate-600">{item.warehouse?.name ?? item.warehouse_id}</td>
                    <td className="py-2.5 px-3 text-right font-mono font-semibold text-rose-700">
                      {item.stock_qty} / {item.min_stock} {item.unit}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      ) : !isFinance ? (
        <WarehouseCapacityChart
          warehouses={liveWarehouses}
          selectedWarehouse={selectedWarehouse}
          onSelectWarehouse={setSelectedWarehouse}
          hideValue={isWarehouseAdmin}
        />
      ) : null}
    </div>
  );
};
