export enum UserRole {
  SUPER_ADMIN = 'super_admin',
  OWNER = 'owner',
  ADMIN_GUDANG = 'admin_gudang',
  PURCHASING = 'purchasing',
  SALES = 'sales',
  FINANCE = 'finance',
}

export type ModuleId =
  | 'dashboard'
  | 'produk'
  | 'supplier'
  | 'pelanggan'
  | 'gudang'
  | 'pembelian'
  | 'penerimaan'
  | 'penjualan'
  | 'pengiriman'
  | 'persediaan'
  | 'transfer_gudang'
  | 'retur'
  | 'pembayaran'
  | 'laporan';

export type AccessLevel = 'full' | 'view' | 'none';

export type WarehouseId = 'all' | 'cikarang' | 'surabaya' | 'bandung' | 'medan';

export type PeriodRange = '7d' | '30d' | '6m' | '1y';

export interface UserAccount {
  id: string;
  name: string;
  email: string;
  password: string;
  role: UserRole;
  roleLabel: string;
  department: string;
  initials: string;
  focusTitle: string;
  focusSummary: string;
  quickHighlights: string[];
}

export interface ModuleDefinition {
  id: ModuleId;
  label: string;
  group: 'Utama' | 'Data Master' | 'Transaksi & Logistik' | 'Persediaan & Retur' | 'Keuangan & Analitik';
  phase: 1 | 2;
  description: string;
  plannedFeatures: string[];
  accessByRole: Record<UserRole, AccessLevel>;
}

export interface TrendPoint {
  label: string;
  penjualan: number;
  pembelian: number;
  orderPenjualan: number;
  orderPembelian: number;
}

export interface CategoryMetric {
  id: string;
  name: string;
  revenue: number;
  sharePercent: number;
  skuCount: number;
  color: string;
}

export interface WarehouseMetric {
  id: Exclude<WarehouseId, 'all'>;
  name: string;
  city: string;
  skuCount: number;
  totalUnits: number;
  stockValue: number;
  capacityPercent: number;
  lowStockCount: number;
  pendingInbound: number;
  pendingOutbound: number;
}

export type ActivityCategory = 'Penjualan' | 'Pembelian' | 'Gudang' | 'Keuangan';

export type ActivityStatus = 'Selesai' | 'Dalam Proses' | 'Menunggu' | 'Perlu Tindakan';

export interface ActivityRecord {
  id: string;
  code: string;
  category: ActivityCategory;
  title: string;
  partner: string;
  warehouseId: Exclude<WarehouseId, 'all'>;
  warehouseName: string;
  timestamp: string;
  amount: number;
  units: number;
  status: ActivityStatus;
  pic: string;
}

export interface LowStockItem {
  sku: string;
  name: string;
  category: string;
  warehouseId: Exclude<WarehouseId, 'all'>;
  warehouseName: string;
  currentStock: number;
  minStock: number;
  unit: string;
  supplier: string;
  leadTimeDays: number;
  suggestedOrder: number;
  severity: 'Kritis' | 'Menipis';
}

export interface TopProductItem {
  sku: string;
  name: string;
  category: string;
  unitsSold: number;
  unitLabel: string;
  revenue: number;
  remainingStock: number;
  growthPercent: number;
}

export interface DashboardSummary {
  totalProduk: number;
  produkBaruBulanIni: number;
  kategoriAktif: number;
  totalStokUnit: number;
  nilaiStokRp: number;
  stokMenipisCount: number;
  totalPembelianRp: number;
  jumlahPO: number;
  poMenungguTerima: number;
  totalPenjualanRp: number;
  jumlahSO: number;
  pertumbuhanPenjualan: number;
  piutangBelumLunasRp: number;
  hutangSupplierRp: number;
  pengirimanAktif: number;
  transferAntarGudang: number;
}
