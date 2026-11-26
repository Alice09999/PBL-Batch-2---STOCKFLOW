import React, { useMemo, useState } from 'react';
import {
  AlertTriangle,
  ArrowDownRight,
  ArrowUpRight,
  Boxes,
  CheckCircle2,
  Clock,
  Download,
  Package,
  Search,
  ShoppingBag,
  ShoppingCart,
  X,
} from 'lucide-react';
import {
  formatNumber,
  formatRupiah,
  getCategoryMetrics,
  getDashboardSummary,
  getTrendSeries,
  LOW_STOCK_ITEMS,
  RECENT_ACTIVITIES,
  TOP_PRODUCTS,
  WAREHOUSE_METRICS,
  WAREHOUSE_OPTIONS,
} from '../data/mockData';
import {
  ActivityCategory,
  ActivityRecord,
  ActivityStatus,
  LowStockItem,
  PeriodRange,
  UserAccount,
  UserRole,
  WarehouseId,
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

const ACTIVITY_FILTERS: Array<'Semua' | ActivityCategory> = [
  'Semua',
  'Penjualan',
  'Pembelian',
  'Gudang',
  'Keuangan',
];

export const DashboardView: React.FC<DashboardViewProps> = ({ currentUser }) => {
  const [selectedWarehouse, setSelectedWarehouse] = useState<WarehouseId>('all');
  const [selectedPeriod, setSelectedPeriod] = useState<PeriodRange>('30d');
  const [activityFilter, setActivityFilter] = useState<'Semua' | ActivityCategory>('Semua');
  const [searchQuery, setSearchQuery] = useState('');
  const [inspectedActivity, setInspectedActivity] = useState<ActivityRecord | null>(null);
  const [inspectedLowStock, setInspectedLowStock] = useState<LowStockItem | null>(null);

  const summary = useMemo(
    () => getDashboardSummary(selectedWarehouse, selectedPeriod),
    [selectedWarehouse, selectedPeriod]
  );

  const trendSeries = useMemo(
    () => getTrendSeries(selectedWarehouse, selectedPeriod),
    [selectedWarehouse, selectedPeriod]
  );

  const categoryMetrics = useMemo(
    () => getCategoryMetrics(selectedWarehouse, selectedPeriod),
    [selectedWarehouse, selectedPeriod]
  );

  const filteredLowStock = useMemo(() => {
    if (selectedWarehouse === 'all') return LOW_STOCK_ITEMS;
    return LOW_STOCK_ITEMS.filter((item) => item.warehouseId === selectedWarehouse);
  }, [selectedWarehouse]);

  const filteredActivities = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return RECENT_ACTIVITIES.filter((act) => {
      const matchWarehouse =
        selectedWarehouse === 'all' || act.warehouseId === selectedWarehouse;
      const matchCategory = activityFilter === 'Semua' || act.category === activityFilter;
      const matchSearch =
        !q ||
        act.code.toLowerCase().includes(q) ||
        act.title.toLowerCase().includes(q) ||
        act.partner.toLowerCase().includes(q) ||
        act.pic.toLowerCase().includes(q);
      return matchWarehouse && matchCategory && matchSearch;
    });
  }, [selectedWarehouse, activityFilter, searchQuery]);

  const currentWarehouseLabel =
    WAREHOUSE_OPTIONS.find((w) => w.id === selectedWarehouse)?.label ?? 'Semua Gudang';
  const currentPeriodLabel =
    PERIOD_OPTIONS.find((p) => p.id === selectedPeriod)?.label ?? '30 Hari';

  const roleSecondaryMetrics = useMemo(() => {
    const grossMargin = Math.max(0, summary.totalPenjualanRp - summary.totalPembelianRp);
    const avgOrderValue = Math.round(summary.totalPenjualanRp / Math.max(1, summary.jumlahSO));

    switch (currentUser.role) {
      case UserRole.OWNER:
        return [
          { label: 'Selisih Arus Bruto', value: formatRupiah(grossMargin, true), note: `Periode ${currentPeriodLabel}` },
          { label: 'Piutang Pelanggan Aktif', value: formatRupiah(summary.piutangBelumLunasRp, true), note: 'Menunggu pelunasan' },
          { label: 'Hutang Dagang Supplier', value: formatRupiah(summary.hutangSupplierRp, true), note: 'Jatuh tempo berjalan' },
        ];
      case UserRole.ADMIN_GUDANG:
        return [
          { label: 'Pengiriman Armada Aktif', value: `${summary.pengirimanAktif} DO`, note: 'Dalam rute distribusi' },
          { label: 'Penerimaan PO Menunggu', value: `${summary.poMenungguTerima} Dokumen`, note: 'Jadwal bongkar muat' },
          { label: 'Transfer Antar Gudang', value: `${summary.transferAntarGudang} Mutasi`, note: 'Sedang dalam perjalanan' },
        ];
      case UserRole.PURCHASING:
        return [
          { label: 'PO Menunggu Kedatangan', value: `${summary.poMenungguTerima} PO`, note: 'Dalam pengiriman supplier' },
          { label: 'SKU Di Bawah Minimum', value: `${summary.stokMenipisCount} Item`, note: 'Perlu pengadaan ulang' },
          { label: 'Kewajiban Tagihan PO', value: formatRupiah(summary.hutangSupplierRp, true), note: 'Termin kredit supplier' },
        ];
      case UserRole.SALES:
        return [
          { label: 'Rata-Rata Nilai Sales Order', value: formatRupiah(avgOrderValue, true), note: `Dari ${summary.jumlahSO} transaksi` },
          { label: 'Pengiriman Pelanggan Aktif', value: `${summary.pengirimanAktif} DO`, note: 'Menuju mitra grosir' },
          { label: 'Piutang Berjalan Pelanggan', value: formatRupiah(summary.piutangBelumLunasRp, true), note: 'Monitoring limit kredit' },
        ];
      case UserRole.FINANCE:
        return [
          { label: 'Piutang Belum Lunas', value: formatRupiah(summary.piutangBelumLunasRp, true), note: 'Tagihan faktur penjualan' },
          { label: 'Hutang ke Supplier', value: formatRupiah(summary.hutangSupplierRp, true), note: 'Tagihan pembelian aktif' },
          { label: 'Selisih Penjualan vs Beli', value: formatRupiah(grossMargin, true), note: `Periode ${currentPeriodLabel}` },
        ];
      default:
        return [
          { label: 'Pengiriman Aktif', value: `${summary.pengirimanAktif} DO`, note: 'Distribusi harian berjalan' },
          { label: 'Transfer Antar Gudang', value: `${summary.transferAntarGudang} Mutasi`, note: 'Penyeimbangan stok cabang' },
          { label: 'Piutang Berjalan', value: formatRupiah(summary.piutangBelumLunasRp, true), note: 'Faktur dalam termin' },
        ];
    }
  }, [currentUser.role, summary, currentPeriodLabel]);

  const handleExportCsv = () => {
    const rows = [
      ['Ringkasan Dashboard StockFlow', currentWarehouseLabel, currentPeriodLabel],
      [],
      ['Metrik', 'Nilai'],
      ['Total Produk (SKU)', String(summary.totalProduk)],
      ['Total Stok Barang (Unit)', String(summary.totalStokUnit)],
      ['Valuasi Persediaan (Rp)', String(summary.nilaiStokRp)],
      ['Total Pembelian (Rp)', String(summary.totalPembelianRp)],
      ['Jumlah PO', String(summary.jumlahPO)],
      ['Total Penjualan (Rp)', String(summary.totalPenjualanRp)],
      ['Jumlah SO', String(summary.jumlahSO)],
      [],
      ['Kode', 'Kategori', 'Deskripsi', 'Mitra', 'Gudang', 'Waktu', 'Nominal (Rp)', 'Status'],
      ...filteredActivities.map((act) => [
        act.code,
        act.category,
        act.title,
        act.partner,
        act.warehouseName,
        act.timestamp,
        String(act.amount),
        act.status,
      ]),
    ];

    const csvContent = rows
      .map((row) => row.map((cell) => `"${String(cell).replace(/"/g, '""')}"`).join(','))
      .join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.setAttribute('download', `stockflow-ringkasan-${selectedWarehouse}-${selectedPeriod}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    URL.revokeObjectURL(url);
  };

  const renderStatusLabel = (status: ActivityStatus) => {
    if (status === 'Selesai') {
      return (
        <span className="inline-flex items-center gap-1.5 text-xs font-medium text-emerald-700 whitespace-nowrap">
          <CheckCircle2 className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />
          Selesai
        </span>
      );
    }
    if (status === 'Dalam Proses') {
      return (
        <span className="inline-flex items-center gap-1.5 text-xs font-medium text-blue-700 whitespace-nowrap">
          <Clock className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />
          Dalam Proses
        </span>
      );
    }
    if (status === 'Menunggu') {
      return (
        <span className="inline-flex items-center gap-1.5 text-xs font-medium text-amber-700 whitespace-nowrap">
          <Clock className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />
          Menunggu
        </span>
      );
    }
    return (
      <span className="inline-flex items-center gap-1.5 text-xs font-medium text-rose-700 whitespace-nowrap">
        <AlertTriangle className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />
        Perlu Tindakan
      </span>
    );
  };

  return (
    <div className="space-y-6">
      {/* Workspace Intro & Filter Toolbar */}
      <section className="flex flex-col xl:flex-row xl:items-end justify-between gap-4">
        <div className="space-y-1">
          <p className="text-xs font-medium text-slate-500">
            {currentUser.roleLabel} · {currentUser.department} · {currentWarehouseLabel}
          </p>
          <h1 className="font-display text-2xl font-semibold tracking-tight text-slate-900">
            Dashboard Analitik Distribusi &amp; Persediaan
          </h1>
          <p className="text-sm text-slate-600 max-w-3xl">{currentUser.focusSummary}</p>
        </div>

        {/* Interactive Controls */}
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

          <button
            type="button"
            onClick={handleExportCsv}
            className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3.5 text-xs font-semibold text-slate-800 hover:bg-slate-50 hover:border-slate-300 transition-colors whitespace-nowrap"
          >
            <Download className="h-3.5 w-3.5 text-slate-600" aria-hidden="true" />
            <span>Ekspor CSV</span>
          </button>
        </div>
      </section>

      {/* Primary 4 Summary KPI Cards */}
      <section aria-label="Ringkasan Metrik Utama" className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        {/* 1. Total Produk */}
        <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <span className="text-xs font-medium text-slate-500">Total Produk Aktif</span>
            <Package className="h-4 w-4 text-slate-400" aria-hidden="true" />
          </div>
          <div className="flex items-baseline justify-between gap-2">
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatNumber(summary.totalProduk)} SKU
            </p>
            <span className="inline-flex items-center gap-0.5 text-xs font-medium text-emerald-700 tabular-nums">
              <ArrowUpRight className="h-3.5 w-3.5" aria-hidden="true" />+{summary.produkBaruBulanIni} baru
            </span>
          </div>
          <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5">
            {summary.kategoriAktif} kategori produk grosir aktif
          </p>
        </article>

        {/* 2. Stok Barang */}
        <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <span className="text-xs font-medium text-slate-500">Total Stok Barang</span>
            <Boxes className="h-4 w-4 text-slate-400" aria-hidden="true" />
          </div>
          <div className="flex items-baseline justify-between gap-2">
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatNumber(summary.totalStokUnit)}
            </p>
            <span className="text-xs font-medium text-amber-700 tabular-nums">
              {summary.stokMenipisCount} SKU menipis
            </span>
          </div>
          <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5 tabular-nums">
            Valuasi persediaan {formatRupiah(summary.nilaiStokRp, true)}
          </p>
        </article>

        {/* 3. Pembelian */}
        <article className="bg-white border border-slate-200 rounded-xl p-5 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <span className="text-xs font-medium text-slate-500">
              Total Pembelian ({currentPeriodLabel})
            </span>
            <ShoppingBag className="h-4 w-4 text-slate-400" aria-hidden="true" />
          </div>
          <div className="flex items-baseline justify-between gap-2">
            <p className="font-mono text-2xl font-bold text-slate-900 tabular-nums">
              {formatRupiah(summary.totalPembelianRp, true)}
            </p>
            <span className="text-xs font-medium text-slate-600 tabular-nums">
              {summary.jumlahPO} PO
            </span>
          </div>
          <p className="text-xs text-slate-500 border-t border-slate-100 pt-2.5 tabular-nums">
            {summary.poMenungguTerima} dokumen PO menunggu penerimaan
          </p>
        </article>

        {/* 4. Penjualan */}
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

      {/* Role-Focused Priority Strip */}
      <section
        aria-label={`Fokus peran ${currentUser.roleLabel}`}
        className="bg-white border border-slate-200 rounded-xl px-5 py-4"
      >
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 items-center">
          <div className="md:pr-4 md:border-r md:border-slate-200">
            <p className="text-xs font-semibold text-blue-700">{currentUser.roleLabel}</p>
            <p className="text-sm font-semibold text-slate-900 mt-0.5">
              {currentUser.focusTitle}
            </p>
          </div>
          {roleSecondaryMetrics.map((item) => (
            <div key={item.label} className="space-y-0.5">
              <p className="text-xs text-slate-500">{item.label}</p>
              <p className="font-mono text-base font-semibold text-slate-900 tabular-nums">
                {item.value}
              </p>
              <p className="text-[11px] text-slate-500">{item.note}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Row 2: Analytical Charts */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
        <div className="lg:col-span-8">
          <SalesPurchaseTrendChart data={trendSeries} periodLabel={currentPeriodLabel} />
        </div>
        <div className="lg:col-span-4">
          <CategoryBreakdownChart categories={categoryMetrics} />
        </div>
      </div>

      {/* Row 3: Warehouse Distribution & Restock Alerts */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
        <div className="lg:col-span-7">
          <WarehouseCapacityChart
            warehouses={WAREHOUSE_METRICS}
            selectedWarehouse={selectedWarehouse}
            onSelectWarehouse={setSelectedWarehouse}
          />
        </div>

        {/* Low Stock Alert Card */}
        <section className="lg:col-span-5 bg-white border border-slate-200 rounded-xl p-5 sm:p-6 flex flex-col">
          <div className="flex items-start justify-between gap-2 pb-4 border-b border-slate-100">
            <div>
              <h2 className="font-display text-base font-semibold text-slate-900">
                Peringatan Stok Minimum
              </h2>
              <p className="text-xs text-slate-500 mt-0.5">
                Daftar SKU yang perlu pengadaan ulang segera
              </p>
            </div>
            <span className="font-mono text-xs font-semibold text-rose-700 tabular-nums">
              {filteredLowStock.length} Item
            </span>
          </div>

          <div className="divide-y divide-slate-100 flex-1 overflow-y-auto max-h-[340px]">
            {filteredLowStock.length === 0 ? (
              <div className="py-10 text-center text-sm text-slate-500">
                Tidak ada item di bawah batas minimum untuk gudang ini.
              </div>
            ) : (
              filteredLowStock.map((item) => (
                <button
                  key={`${item.sku}-${item.warehouseId}`}
                  type="button"
                  onClick={() => setInspectedLowStock(item)}
                  className="w-full py-3 px-2 text-left hover:bg-slate-50 rounded-lg transition-colors flex items-start justify-between gap-3"
                >
                  <div className="min-w-0">
                    <p className="text-xs font-mono text-slate-500">{item.sku}</p>
                    <p className="text-sm font-medium text-slate-900 truncate mt-0.5">
                      {item.name}
                    </p>
                    <p className="text-xs text-slate-500 mt-0.5">
                      {item.warehouseName} · {item.supplier}
                    </p>
                  </div>

                  <div className="text-right shrink-0">
                    <span
                      className={`inline-flex items-center gap-1 text-xs font-semibold ${
                        item.severity === 'Kritis' ? 'text-rose-700' : 'text-amber-700'
                      }`}
                    >
                      <AlertTriangle className="h-3.5 w-3.5" aria-hidden="true" />
                      {item.severity}
                    </span>
                    <p className="font-mono text-xs text-slate-700 tabular-nums mt-1">
                      <strong className="text-slate-900">{item.currentStock}</strong> / {item.minStock}{' '}
                      {item.unit}
                    </p>
                  </div>
                </button>
              ))
            )}
          </div>
        </section>
      </div>

      {/* Row 4: Recent Business Activities & Top Products */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
        {/* Recent Business Activity Summary */}
        <section className="lg:col-span-8 bg-white border border-slate-200 rounded-xl p-5 sm:p-6 space-y-4">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
              <h2 className="font-display text-base font-semibold text-slate-900">
                Ringkasan Aktivitas Bisnis Terbaru
              </h2>
              <p className="text-xs text-slate-500 mt-0.5">
                Catatan transaksi penjualan, pembelian, gudang, dan pembayaran
              </p>
            </div>

            {/* Search Input */}
            <div className="relative w-full sm:w-64">
              <Search
                className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 h-3.5 w-3.5 text-slate-400"
                aria-hidden="true"
              />
              <input
                type="search"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder="Cari kode, mitra, atau PIC..."
                aria-label="Cari aktivitas transaksi"
                className="w-full h-9 rounded-lg border border-slate-200 bg-slate-50 pl-8 pr-3 text-xs text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:bg-white focus:outline-none focus:ring-2 focus:ring-blue-600/15"
              />
            </div>
          </div>

          {/* Segmented Activity Type Filters */}
          <div
            role="group"
            aria-label="Filter kategori aktivitas"
            className="flex flex-wrap items-center gap-1 p-1 bg-slate-100 rounded-lg w-fit"
          >
            {ACTIVITY_FILTERS.map((cat) => {
              const active = activityFilter === cat;
              return (
                <button
                  key={cat}
                  type="button"
                  onClick={() => setActivityFilter(cat)}
                  className={`px-3 py-1.5 text-xs font-medium rounded-md transition-colors whitespace-nowrap ${
                    active
                      ? 'bg-white text-slate-900 shadow-xs'
                      : 'text-slate-600 hover:text-slate-900'
                  }`}
                >
                  {cat}
                </button>
              );
            })}
          </div>

          {/* Activity Table */}
          <div className="overflow-x-auto border-t border-slate-100">
            {filteredActivities.length === 0 ? (
              <div className="py-10 text-center space-y-2">
                <p className="text-sm text-slate-600">
                  Tidak ada aktivitas yang cocok dengan filter atau kata kunci Anda.
                </p>
                <button
                  type="button"
                  onClick={() => {
                    setActivityFilter('Semua');
                    setSearchQuery('');
                    setSelectedWarehouse('all');
                  }}
                  className="text-xs font-semibold text-blue-700 hover:underline"
                >
                  Reset Semua Filter
                </button>
              </div>
            ) : (
              <table className="w-full text-left border-collapse min-w-[660px]">
                <thead>
                  <tr className="border-b border-slate-200 text-[11px] font-semibold text-slate-500">
                    <th className="py-2.5 pr-3">Dokumen</th>
                    <th className="py-2.5 px-3">Aktivitas &amp; Mitra</th>
                    <th className="py-2.5 px-3">Gudang</th>
                    <th className="py-2.5 px-3 text-right">Nilai</th>
                    <th className="py-2.5 pl-3 text-right">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100 text-xs">
                  {filteredActivities.map((act) => (
                    <tr
                      key={act.id}
                      onClick={() => setInspectedActivity(act)}
                      className="hover:bg-slate-50 cursor-pointer transition-colors"
                    >
                      <td className="py-3 pr-3 align-top">
                        <span className="font-mono font-semibold text-slate-900 block">
                          {act.code}
                        </span>
                        <span className="text-[11px] text-slate-500">{act.category}</span>
                      </td>
                      <td className="py-3 px-3 align-top">
                        <p className="font-medium text-slate-900">{act.title}</p>
                        <p className="text-[11px] text-slate-500 mt-0.5">
                          {act.partner} · {act.timestamp}
                        </p>
                      </td>
                      <td className="py-3 px-3 align-top text-slate-600 whitespace-nowrap">
                        {act.warehouseName}
                      </td>
                      <td className="py-3 px-3 align-top text-right font-mono font-semibold text-slate-900 tabular-nums whitespace-nowrap">
                        {formatRupiah(act.amount)}
                      </td>
                      <td className="py-3 pl-3 align-top text-right">
                        {renderStatusLabel(act.status)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </section>

        {/* Top 5 Fast-Moving Products */}
        <section className="lg:col-span-4 bg-white border border-slate-200 rounded-xl p-5 sm:p-6 flex flex-col">
          <div className="pb-4 border-b border-slate-100">
            <h2 className="font-display text-base font-semibold text-slate-900">
              Produk Bergerak Cepat
            </h2>
            <p className="text-xs text-slate-500 mt-0.5">
              5 SKU dengan volume distribusi tertinggi bulan ini
            </p>
          </div>

          <div className="divide-y divide-slate-100 mt-1 flex-1">
            {TOP_PRODUCTS.map((prod, idx) => (
              <div key={prod.sku} className="py-3.5 flex items-start justify-between gap-3">
                <div className="flex items-start gap-2.5 min-w-0">
                  <span className="font-mono text-xs font-semibold text-slate-400 mt-0.5 tabular-nums">
                    0{idx + 1}
                  </span>
                  <div className="min-w-0">
                    <p className="text-sm font-medium text-slate-900 truncate">{prod.name}</p>
                    <p className="text-xs text-slate-500 mt-0.5 tabular-nums">
                      {formatNumber(prod.unitsSold)} {prod.unitLabel} · Sisa{' '}
                      {formatNumber(prod.remainingStock)}
                    </p>
                  </div>
                </div>

                <div className="text-right shrink-0">
                  <p className="font-mono text-xs font-semibold text-slate-900 tabular-nums">
                    {formatRupiah(prod.revenue, true)}
                  </p>
                  <p className="inline-flex items-center gap-0.5 text-[11px] font-medium text-emerald-700 tabular-nums mt-0.5">
                    {prod.growthPercent >= 0 ? (
                      <ArrowUpRight className="h-3 w-3" aria-hidden="true" />
                    ) : (
                      <ArrowDownRight className="h-3 w-3" aria-hidden="true" />
                    )}
                    +{prod.growthPercent}%
                  </p>
                </div>
              </div>
            ))}
          </div>
        </section>
      </div>

      {/* Activity Detail Modal */}
      {inspectedActivity && (
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="activity-modal-title"
          className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-slate-950/60 backdrop-blur-xs"
        >
          <div className="bg-white border border-slate-200 rounded-xl w-full max-w-lg overflow-hidden shadow-xl">
            <div className="flex items-start justify-between gap-4 px-6 py-4 border-b border-slate-200">
              <div>
                <p className="font-mono text-xs font-semibold text-blue-700">
                  {inspectedActivity.code} · {inspectedActivity.category}
                </p>
                <h3
                  id="activity-modal-title"
                  className="font-display text-base font-semibold text-slate-900 mt-0.5"
                >
                  {inspectedActivity.title}
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setInspectedActivity(null)}
                aria-label="Tutup detail transaksi"
                className="flex h-8 w-8 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100"
              >
                <X className="h-4 w-4" aria-hidden="true" />
              </button>
            </div>

            <div className="p-6 space-y-4 text-sm">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <p className="text-xs text-slate-500">Mitra / Relasi</p>
                  <p className="font-medium text-slate-900 mt-0.5">{inspectedActivity.partner}</p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Lokasi Gudang</p>
                  <p className="font-medium text-slate-900 mt-0.5">
                    {inspectedActivity.warehouseName}
                  </p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Waktu Pencatatan</p>
                  <p className="font-medium text-slate-900 mt-0.5">{inspectedActivity.timestamp}</p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Penanggung Jawab (PIC)</p>
                  <p className="font-medium text-slate-900 mt-0.5">{inspectedActivity.pic}</p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Kuantitas Barang</p>
                  <p className="font-mono font-semibold text-slate-900 tabular-nums mt-0.5">
                    {formatNumber(inspectedActivity.units)} unit
                  </p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Nilai Transaksi</p>
                  <p className="font-mono font-semibold text-slate-900 tabular-nums mt-0.5">
                    {formatRupiah(inspectedActivity.amount)}
                  </p>
                </div>
              </div>

              <div className="pt-3 border-t border-slate-100 flex items-center justify-between">
                <span className="text-xs text-slate-500">Status Dokumen</span>
                {renderStatusLabel(inspectedActivity.status)}
              </div>
            </div>

            <div className="px-6 py-3.5 bg-slate-50 border-t border-slate-200 flex justify-end">
              <button
                type="button"
                onClick={() => setInspectedActivity(null)}
                className="rounded-lg bg-slate-900 px-4 py-2 text-xs font-semibold text-white hover:bg-slate-800"
              >
                Tutup
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Low Stock Detail Modal */}
      {inspectedLowStock && (
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="lowstock-modal-title"
          className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-slate-950/60 backdrop-blur-xs"
        >
          <div className="bg-white border border-slate-200 rounded-xl w-full max-w-lg overflow-hidden shadow-xl">
            <div className="flex items-start justify-between gap-4 px-6 py-4 border-b border-slate-200">
              <div>
                <p className="font-mono text-xs font-semibold text-rose-700">
                  {inspectedLowStock.sku} · Status {inspectedLowStock.severity}
                </p>
                <h3
                  id="lowstock-modal-title"
                  className="font-display text-base font-semibold text-slate-900 mt-0.5"
                >
                  {inspectedLowStock.name}
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setInspectedLowStock(null)}
                aria-label="Tutup detail peringatan stok"
                className="flex h-8 w-8 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100"
              >
                <X className="h-4 w-4" aria-hidden="true" />
              </button>
            </div>

            <div className="p-6 space-y-4 text-sm">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <p className="text-xs text-slate-500">Gudang</p>
                  <p className="font-medium text-slate-900 mt-0.5">
                    {inspectedLowStock.warehouseName}
                  </p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Supplier Utama</p>
                  <p className="font-medium text-slate-900 mt-0.5">{inspectedLowStock.supplier}</p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Stok Tersedia Saat Ini</p>
                  <p className="font-mono font-semibold text-rose-700 tabular-nums mt-0.5">
                    {inspectedLowStock.currentStock} {inspectedLowStock.unit}
                  </p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Batas Stok Minimum</p>
                  <p className="font-mono font-semibold text-slate-900 tabular-nums mt-0.5">
                    {inspectedLowStock.minStock} {inspectedLowStock.unit}
                  </p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Lead Time Pengiriman</p>
                  <p className="font-mono font-medium text-slate-900 tabular-nums mt-0.5">
                    {inspectedLowStock.leadTimeDays} hari kerja
                  </p>
                </div>
                <div>
                  <p className="text-xs text-slate-500">Rekomendasi Kuantitas PO</p>
                  <p className="font-mono font-semibold text-blue-700 tabular-nums mt-0.5">
                    {inspectedLowStock.suggestedOrder} {inspectedLowStock.unit}
                  </p>
                </div>
              </div>
              <p className="text-xs text-slate-500 border-t border-slate-100 pt-3">
                Pembuatan dokumen Purchase Order langsung akan tersedia setelah modul Pembelian aktif pada Tahap 2.
              </p>
            </div>

            <div className="px-6 py-3.5 bg-slate-50 border-t border-slate-200 flex justify-end">
              <button
                type="button"
                onClick={() => setInspectedLowStock(null)}
                className="rounded-lg bg-slate-900 px-4 py-2 text-xs font-semibold text-white hover:bg-slate-800"
              >
                Tutup
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
