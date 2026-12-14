import React, { useState } from 'react';
import { BarChart3, TrendingUp } from 'lucide-react';
import { formatNumber, formatRupiah } from '../data/mockData';
import { CategoryMetric, TrendPoint, WarehouseId, WarehouseMetric } from '../types/stockflow';

interface SalesPurchaseTrendChartProps {
  data: TrendPoint[];
  periodLabel: string;
}

export const SalesPurchaseTrendChart: React.FC<SalesPurchaseTrendChartProps> = ({
  data,
  periodLabel,
}) => {
  const [chartMode, setChartMode] = useState<'bar' | 'line'>('bar');
  const [hoveredIndex, setHoveredIndex] = useState<number | null>(null);

  const maxVal = Math.max(...data.flatMap((d) => [d.penjualan, d.pembelian]), 1);
  const niceMax = Math.ceil(maxVal / 100_000_000) * 100_000_000;
  const activePoint = hoveredIndex !== null ? data[hoveredIndex] : data[data.length - 1];

  // SVG coordinate system for line mode
  const svgWidth = 680;
  const svgHeight = 220;
  const padX = 24;
  const padY = 16;
  const innerW = svgWidth - padX * 2;
  const innerH = svgHeight - padY * 2;

  const getX = (idx: number) =>
    data.length <= 1 ? padX + innerW / 2 : padX + (idx / (data.length - 1)) * innerW;
  const getY = (val: number) => padY + innerH - (val / niceMax) * innerH;

  const salesPoints = data.map((d, i) => `${getX(i)},${getY(d.penjualan)}`).join(' ');
  const purchasePoints = data.map((d, i) => `${getX(i)},${getY(d.pembelian)}`).join(' ');
  const salesAreaPath =
    data.length > 0
      ? `M ${getX(0)},${padY + innerH} L ${data
          .map((d, i) => `${getX(i)},${getY(d.penjualan)}`)
          .join(' L ')} L ${getX(data.length - 1)},${padY + innerH} Z`
      : '';

  const yTicks = [1, 0.75, 0.5, 0.25, 0];

  return (
    <section className="bg-white border border-slate-200 rounded-xl p-5 sm:p-6 flex flex-col justify-between">
      {/* Card Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-4 border-b border-slate-100">
        <div>
          <h2 className="font-display text-base font-semibold text-slate-900">
            Tren Penjualan vs Pembelian
          </h2>
          <p className="text-xs text-slate-500 mt-0.5">
            Perbandingan nilai omzet dan pengadaan barang · {periodLabel}
          </p>
        </div>

        <div className="flex items-center gap-3">
          {/* Legend */}
          <div className="hidden md:flex items-center gap-4 text-xs text-slate-600 mr-1">
            <span className="inline-flex items-center gap-1.5">
              <span className="h-2.5 w-2.5 rounded-xs bg-blue-700" aria-hidden="true" />
              Penjualan (SO)
            </span>
            <span className="inline-flex items-center gap-1.5">
              <span className="h-2.5 w-2.5 rounded-xs bg-teal-600" aria-hidden="true" />
              Pembelian (PO)
            </span>
          </div>

          {/* Mode Segmented Toggle */}
          <div
            role="group"
            aria-label="Mode tampilan grafik"
            className="inline-flex items-center rounded-lg bg-slate-100 p-1"
          >
            <button
              type="button"
              onClick={() => setChartMode('bar')}
              className={`inline-flex items-center gap-1.5 rounded-md px-2.5 py-1.5 text-xs font-medium transition-colors whitespace-nowrap ${
                chartMode === 'bar'
                  ? 'bg-white text-slate-900 shadow-xs'
                  : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              <BarChart3 className="h-3.5 w-3.5" aria-hidden="true" />
              Batang
            </button>
            <button
              type="button"
              onClick={() => setChartMode('line')}
              className={`inline-flex items-center gap-1.5 rounded-md px-2.5 py-1.5 text-xs font-medium transition-colors whitespace-nowrap ${
                chartMode === 'line'
                  ? 'bg-white text-slate-900 shadow-xs'
                  : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              <TrendingUp className="h-3.5 w-3.5" aria-hidden="true" />
              Garis
            </button>
          </div>
        </div>
      </div>

      {/* Focused Period Readout Strip */}
      {activePoint && (
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 py-3.5 border-b border-slate-100 text-xs">
          <div>
            <span className="text-slate-500 block">Periode Fokus</span>
            <span className="font-semibold text-slate-900 mt-0.5 block">{activePoint.label}</span>
          </div>
          <div>
            <span className="text-slate-500 block">Penjualan ({activePoint.orderPenjualan} SO)</span>
            <span className="font-mono font-semibold text-blue-700 tabular-nums mt-0.5 block">
              {formatRupiah(activePoint.penjualan, true)}
            </span>
          </div>
          <div>
            <span className="text-slate-500 block">Pembelian ({activePoint.orderPembelian} PO)</span>
            <span className="font-mono font-semibold text-teal-700 tabular-nums mt-0.5 block">
              {formatRupiah(activePoint.pembelian, true)}
            </span>
          </div>
          <div>
            <span className="text-slate-500 block">Selisih Arus Bruto</span>
            <span className="font-mono font-semibold text-slate-900 tabular-nums mt-0.5 block">
              +{formatRupiah(Math.max(0, activePoint.penjualan - activePoint.pembelian), true)}
            </span>
          </div>
        </div>
      )}

      {/* Chart Canvas */}
      <div className="pt-5">
        {chartMode === 'bar' ? (
          <div className="flex gap-3">
            {/* Y-Axis Labels */}
            <div className="hidden sm:flex flex-col justify-between text-right text-[11px] font-mono text-slate-400 tabular-nums pb-7 w-16 shrink-0">
              {yTicks.map((t) => (
                <span key={t}>{t === 0 ? 'Rp 0' : formatRupiah(niceMax * t, true)}</span>
              ))}
            </div>

            {/* Bars Container */}
            <div className="flex-1 relative">
              {/* Gridlines */}
              <div
                aria-hidden="true"
                className="absolute inset-x-0 top-0 bottom-7 flex flex-col justify-between pointer-events-none"
              >
                {yTicks.map((t) => (
                  <div key={t} className="border-b border-dashed border-slate-200/80 w-full" />
                ))}
              </div>

              <div className="relative z-10 h-56 flex items-end justify-between gap-1.5 sm:gap-3 pt-2">
                {data.map((point, idx) => {
                  const salesHeight = Math.max(4, (point.penjualan / niceMax) * 100);
                  const purchaseHeight = Math.max(4, (point.pembelian / niceMax) * 100);
                  const isHovered = hoveredIndex === idx;

                  return (
                    <button
                      key={point.label}
                      type="button"
                      onMouseEnter={() => setHoveredIndex(idx)}
                      onMouseLeave={() => setHoveredIndex(null)}
                      onFocus={() => setHoveredIndex(idx)}
                      onBlur={() => setHoveredIndex(null)}
                      aria-label={`${point.label}: Penjualan ${formatRupiah(point.penjualan)}, Pembelian ${formatRupiah(point.pembelian)}`}
                      className={`group flex-1 h-full flex flex-col justify-end items-center rounded-md px-0.5 transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-600 ${
                        isHovered ? 'bg-slate-50' : ''
                      }`}
                    >
                      <div className="w-full flex-1 flex items-end justify-center gap-1 sm:gap-1.5 pb-2">
                        <div
                          style={{ height: `${salesHeight}%` }}
                          className={`w-full max-w-[18px] rounded-t-sm transition-opacity ${
                            isHovered ? 'bg-blue-800' : 'bg-blue-700'
                          }`}
                        />
                        <div
                          style={{ height: `${purchaseHeight}%` }}
                          className={`w-full max-w-[18px] rounded-t-sm transition-opacity ${
                            isHovered ? 'bg-teal-700' : 'bg-teal-600'
                          }`}
                        />
                      </div>
                      <span
                        className={`text-[11px] leading-tight truncate max-w-full pb-0.5 ${
                          isHovered ? 'font-semibold text-slate-900' : 'text-slate-500'
                        }`}
                      >
                        {point.label}
                      </span>
                    </button>
                  );
                })}
              </div>
            </div>
          </div>
        ) : (
          <div className="flex gap-3">
            <div className="hidden sm:flex flex-col justify-between text-right text-[11px] font-mono text-slate-400 tabular-nums pb-7 w-16 shrink-0">
              {yTicks.map((t) => (
                <span key={t}>{t === 0 ? 'Rp 0' : formatRupiah(niceMax * t, true)}</span>
              ))}
            </div>

            <div className="flex-1">
              <div className="relative h-56 w-full">
                <svg
                  viewBox={`0 0 ${svgWidth} ${svgHeight}`}
                  className="w-full h-48 overflow-visible"
                  preserveAspectRatio="none"
                  role="img"
                  aria-label="Grafik garis tren penjualan dan pembelian"
                >
                  <defs>
                    <linearGradient id="salesFill" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="0%" stopColor="#1d4ed8" stopOpacity="0.18" />
                      <stop offset="100%" stopColor="#1d4ed8" stopOpacity="0.0" />
                    </linearGradient>
                  </defs>

                  {yTicks.map((t) => {
                    const y = padY + innerH * (1 - t);
                    return (
                      <line
                        key={t}
                        x1={padX}
                        x2={svgWidth - padX}
                        y1={y}
                        y2={y}
                        stroke="#e2e8f0"
                        strokeDasharray="4 4"
                      />
                    );
                  })}

                  <path d={salesAreaPath} fill="url(#salesFill)" />

                  <polyline
                    fill="none"
                    stroke="#0f766e"
                    strokeWidth="2.5"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    points={purchasePoints}
                  />
                  <polyline
                    fill="none"
                    stroke="#1d4ed8"
                    strokeWidth="2.75"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    points={salesPoints}
                  />

                  {data.map((point, idx) => {
                    const cx = getX(idx);
                    const sy = getY(point.penjualan);
                    const py = getY(point.pembelian);
                    const active = hoveredIndex === idx;
                    return (
                      <g key={point.label}>
                        {active && (
                          <line
                            x1={cx}
                            x2={cx}
                            y1={padY}
                            y2={padY + innerH}
                            stroke="#94a3b8"
                            strokeWidth="1"
                            strokeDasharray="3 3"
                          />
                        )}
                        <circle
                          cx={cx}
                          cy={py}
                          r={active ? 5 : 3.5}
                          fill="#ffffff"
                          stroke="#0f766e"
                          strokeWidth="2"
                        />
                        <circle
                          cx={cx}
                          cy={sy}
                          r={active ? 5.5 : 4}
                          fill="#ffffff"
                          stroke="#1d4ed8"
                          strokeWidth="2.5"
                        />
                        <rect
                          x={cx - 18}
                          y={0}
                          width={36}
                          height={svgHeight}
                          fill="transparent"
                          className="cursor-pointer"
                          onMouseEnter={() => setHoveredIndex(idx)}
                          onMouseLeave={() => setHoveredIndex(null)}
                        />
                      </g>
                    );
                  })}
                </svg>

                <div className="flex items-center justify-between gap-1 pt-1 px-2">
                  {data.map((point, idx) => (
                    <button
                      key={point.label}
                      type="button"
                      onMouseEnter={() => setHoveredIndex(idx)}
                      onMouseLeave={() => setHoveredIndex(null)}
                      onClick={() => setHoveredIndex(idx)}
                      className={`text-[11px] truncate ${
                        hoveredIndex === idx ? 'font-semibold text-slate-900' : 'text-slate-500'
                      }`}
                    >
                      {point.label}
                    </button>
                  ))}
                </div>
              </div>
            </div>
          </div>
        )}
      </div>
    </section>
  );
};

interface CategoryBreakdownChartProps {
  categories: CategoryMetric[];
}

export const CategoryBreakdownChart: React.FC<CategoryBreakdownChartProps> = ({ categories }) => {
  const [selectedCatId, setSelectedCatId] = useState<string | null>(null);
  const totalRevenue = categories.reduce((sum, c) => sum + c.revenue, 0);
  const activeCategory = categories.find((c) => c.id === selectedCatId) ?? null;

  // Compute SVG donut segments
  const radius = 58;
  const circumference = 2 * Math.PI * radius;
  let accumulatedPercent = 0;

  return (
    <section className="bg-white border border-slate-200 rounded-xl p-5 sm:p-6 flex flex-col justify-between">
      <div className="pb-4 border-b border-slate-100">
        <h2 className="font-display text-base font-semibold text-slate-900">
          Kontribusi Kategori Produk
        </h2>
        <p className="text-xs text-slate-500 mt-0.5">
          Distribusi omzet penjualan berdasarkan kelompok barang
        </p>
      </div>

      {/* Donut SVG + Center Metric */}
      <div className="py-5 flex items-center justify-center">
        <div className="relative h-40 w-40">
          <svg viewBox="0 0 160 160" className="h-full w-full -rotate-90" role="img" aria-label="Grafik donat kontribusi kategori">
            <circle
              cx="80"
              cy="80"
              r={radius}
              fill="none"
              stroke="#f1f5f9"
              strokeWidth="18"
            />
            {categories.map((cat) => {
              const strokeLength = (cat.sharePercent / 100) * circumference;
              const strokeDashoffset = -(accumulatedPercent / 100) * circumference;
              accumulatedPercent += cat.sharePercent;
              const isDimmed = selectedCatId !== null && selectedCatId !== cat.id;

              return (
                <circle
                  key={cat.id}
                  cx="80"
                  cy="80"
                  r={radius}
                  fill="none"
                  stroke={cat.color}
                  strokeWidth={selectedCatId === cat.id ? 21 : 18}
                  strokeDasharray={`${Math.max(0, strokeLength - 2)} ${circumference}`}
                  strokeDashoffset={strokeDashoffset}
                  opacity={isDimmed ? 0.35 : 1}
                  className="cursor-pointer transition-opacity duration-150"
                  onMouseEnter={() => setSelectedCatId(cat.id)}
                  onMouseLeave={() => setSelectedCatId(null)}
                  onClick={() =>
                    setSelectedCatId((prev) => (prev === cat.id ? null : cat.id))
                  }
                />
              );
            })}
          </svg>

          <div className="absolute inset-0 flex flex-col items-center justify-center text-center px-3 pointer-events-none">
            <span className="text-[11px] text-slate-500">
              {activeCategory ? `${activeCategory.sharePercent}% Porsi` : 'Total Omzet'}
            </span>
            <span className="font-mono text-sm font-bold text-slate-900 tabular-nums mt-0.5">
              {formatRupiah(activeCategory ? activeCategory.revenue : totalRevenue, true)}
            </span>
          </div>
        </div>
      </div>

      {/* Category Breakdown List */}
      <div className="space-y-2 border-t border-slate-100 pt-4">
        {categories.map((cat) => {
          const isSelected = selectedCatId === cat.id;
          return (
            <button
              key={cat.id}
              type="button"
              onMouseEnter={() => setSelectedCatId(cat.id)}
              onMouseLeave={() => setSelectedCatId(null)}
              onClick={() => setSelectedCatId((prev) => (prev === cat.id ? null : cat.id))}
              className={`w-full flex items-center justify-between gap-2 rounded-lg px-2.5 py-1.5 text-left transition-colors ${
                isSelected ? 'bg-slate-100' : 'hover:bg-slate-50'
              }`}
            >
              <div className="flex items-center gap-2 min-w-0">
                <span
                  className="h-2.5 w-2.5 rounded-xs shrink-0"
                  style={{ backgroundColor: cat.color }}
                  aria-hidden="true"
                />
                <span className="text-xs font-medium text-slate-700 truncate">{cat.name}</span>
              </div>
              <div className="flex items-center gap-3 shrink-0 font-mono text-xs tabular-nums">
                <span className="text-slate-500">{cat.sharePercent}%</span>
                <span className="font-semibold text-slate-900 w-20 text-right">
                  {formatRupiah(cat.revenue, true)}
                </span>
              </div>
            </button>
          );
        })}
      </div>
    </section>
  );
};

interface WarehouseCapacityChartProps {
  warehouses: WarehouseMetric[];
  selectedWarehouse: WarehouseId;
  onSelectWarehouse: (id: WarehouseId) => void;
  hideValue?: boolean;
}

export const WarehouseCapacityChart: React.FC<WarehouseCapacityChartProps> = ({
  warehouses,
  selectedWarehouse,
  onSelectWarehouse,
  hideValue = false,
}) => {
  return (
    <section className="bg-white border border-slate-200 rounded-xl p-5 sm:p-6">
      <div className="flex flex-wrap items-center justify-between gap-3 pb-4 border-b border-slate-100">
        <div>
          <h2 className="font-display text-base font-semibold text-slate-900">
            Distribusi &amp; Utilisasi Kapasitas Gudang
          </h2>
          <p className="text-xs text-slate-500 mt-0.5">
            Klik baris gudang untuk memfokuskan metrik dashboard pada lokasi tersebut
          </p>
        </div>

        {selectedWarehouse !== 'all' && (
          <button
            type="button"
            onClick={() => onSelectWarehouse('all')}
            className="text-xs font-medium text-blue-700 hover:text-blue-800 hover:underline whitespace-nowrap"
          >
            Tampilkan Semua Gudang
          </button>
        )}
      </div>

      <div className="divide-y divide-slate-100 mt-1">
        {warehouses.map((wh) => {
          const isActive = selectedWarehouse === wh.id;
          const barColor =
            wh.capacityPercent >= 80
              ? 'bg-amber-600'
              : wh.capacityPercent >= 70
              ? 'bg-blue-700'
              : 'bg-teal-600';

          return (
            <button
              key={wh.id}
              type="button"
              onClick={() => onSelectWarehouse(isActive ? 'all' : wh.id)}
              className={`w-full py-3.5 px-2.5 text-left rounded-lg transition-colors ${
                isActive ? 'bg-blue-50/70' : 'hover:bg-slate-50'
              }`}
            >
              <div className="flex flex-wrap items-center justify-between gap-2 mb-2">
                <div>
                  <div className="flex items-center gap-2">
                    <span className="text-sm font-semibold text-slate-900">{wh.name}</span>
                    {isActive && (
                      <span className="text-xs font-medium text-blue-700">· Filter Aktif</span>
                    )}
                  </div>
                  <p className="text-xs text-slate-500 mt-0.5">
                    {wh.city} · {wh.skuCount} SKU · {wh.pendingInbound} Masuk · {wh.pendingOutbound} Kirim
                  </p>
                </div>

                <div className="text-right font-mono tabular-nums">
                  {!hideValue && (
                    <p className="text-sm font-semibold text-slate-900">
                      {formatRupiah(wh.stockValue, true)}
                    </p>
                  )}
                  <p className={hideValue ? 'text-sm font-semibold text-slate-900' : 'text-xs text-slate-500'}>
                    {formatNumber(wh.totalUnits)} unit
                  </p>
                </div>
              </div>

              <div className="flex items-center gap-3">
                <div className="flex-1 h-2 bg-slate-100 rounded-full overflow-hidden">
                  <div
                    className={`h-full rounded-full transition-all duration-200 ${barColor}`}
                    style={{ width: `${wh.capacityPercent}%` }}
                  />
                </div>
                <span className="font-mono text-xs font-medium text-slate-700 tabular-nums w-16 text-right">
                  {wh.capacityPercent}% terisi
                </span>
              </div>
            </button>
          );
        })}
      </div>
    </section>
  );
};
