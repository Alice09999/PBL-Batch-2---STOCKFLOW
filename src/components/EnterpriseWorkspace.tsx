import React, { useCallback, useEffect, useState } from 'react';
import {
  AlertTriangle,
  CheckCircle2,
  DatabaseBackup,
  FileCheck2,
  HardDriveDownload,
  Lock,
  MessageSquare,
  Plus,
  RefreshCw,
  RotateCcw,
  Search,
  ShieldAlert,
  ShieldCheck,
  Trash2,
  XCircle,
} from 'lucide-react';
import {
  api,
  ApiApproval,
  ApiAuditLog,
  ApiBackupItem,
  ApiCustomer,
  ApiExecutiveReport,
  ApiPayment,
  ApiPaymentsResponse,
  ApiProduct,
  ApiStockMovement,
  ApiSupplier,
  ApiUser,
  ApiManagedUser,
} from '../lib/api';

export type EnterpriseTab =
  | 'products'
  | 'suppliers'
  | 'customers'
  | 'movements'
  | 'opname'
  | 'approvals'
  | 'payments'
  | 'reports'
  | 'users'
  | 'audit'
  | 'backups';

interface EnterpriseWorkspaceProps {
  tab: EnterpriseTab;
  apiUser: ApiUser;
  onBackToDashboard: () => void;
}

export const EnterpriseWorkspace: React.FC<EnterpriseWorkspaceProps> = ({
  tab,
  apiUser,
  onBackToDashboard,
}) => {
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  // Products state
  const [products, setProducts] = useState<ApiProduct[]>([]);
  const [productPage, setProductPage] = useState(1);
  const [productLastPage, setProductLastPage] = useState(1);
  const [productTotal, setProductTotal] = useState(0);
  const [productSearch, setProductSearch] = useState('');
  const [showTrashed, setShowTrashed] = useState(false);

  // Approvals state
  const [approvals, setApprovals] = useState<ApiApproval[]>([]);
  const [approvalStatus, setApprovalStatus] = useState('all');
  const [newTitle, setNewTitle] = useState('');
  const [newType, setNewType] = useState<'po' | 'transfer' | 'retur'>(
    apiUser.role === 'admin_gudang' ? 'transfer' : apiUser.role === 'sales' ? 'retur' : 'po'
  );
  const [newPartner, setNewPartner] = useState('');
  const [newAmount, setNewAmount] = useState('25000000');
  const [newUnits, setNewUnits] = useState('100');

  // Audit state
  const [auditLogs, setAuditLogs] = useState<ApiAuditLog[]>([]);
  const [auditPage, setAuditPage] = useState(1);
  const [auditLastPage, setAuditLastPage] = useState(1);
  const [chainResult, setChainResult] = useState<{
    valid: boolean;
    checked_count: number;
    broken_sequence: number | null;
    reason: string | null;
  } | null>(null);

  // Backups state
  const [backups, setBackups] = useState<ApiBackupItem[]>([]);

  // Payments state
  const [payments, setPayments] = useState<ApiPayment[]>([]);
  const [paymentSummary, setPaymentSummary] = useState<ApiPaymentsResponse['summary'] | null>(null);
  const [paymentDirection, setPaymentDirection] = useState(
    apiUser.role === 'purchasing' ? 'payable' : apiUser.role === 'sales' ? 'receivable' : 'all'
  );
  const [payingInvoice, setPayingInvoice] = useState<ApiPayment | null>(null);
  const [payAmount, setPayAmount] = useState('');
  const [payMethod, setPayMethod] = useState('Transfer BCA');

  // Rejection reason state
  const [rejectingId, setRejectingId] = useState<number | null>(null);
  const [rejectReason, setRejectReason] = useState('');

  // Approval comments state
  const [openCommentId, setOpenCommentId] = useState<number | null>(null);
  const [approvalComments, setApprovalComments] = useState<
    Array<{ id: number; comment: string; created_at: string; user?: { id: number; name: string; role_label: string } }>
  >([]);
  const [newComment, setNewComment] = useState('');

  // Bulk CSV import, Accounting Periods, Report Favorites
  const [importOpen, setImportOpen] = useState(false);
  const [csvText, setCsvText] = useState(
    'sku,name,category,warehouse_id,stock_qty,min_stock,unit,unit_price,supplier_name\nSKU-901,Minyak Goreng 2L,Sembako,cikarang,50,15,Karton,240000,PT Sinar Mas'
  );
  const [periods, setPeriods] = useState<Array<{ id: number; period_ym: string; is_closed: boolean; closed_at: string | null }>>([]);
  const [periodYm, setPeriodYm] = useState(() => new Date().toISOString().slice(0, 7));
  const [favorites, setFavorites] = useState<Array<{ id: number; name: string; filters: Record<string, string> }>>([]);
  const [favName, setFavName] = useState('');

  // Suppliers & Customers state
  const [suppliers, setSuppliers] = useState<ApiSupplier[]>([]);
  const [customers, setCustomers] = useState<ApiCustomer[]>([]);

  // Managed users state (Super Admin)
  const [managedUsers, setManagedUsers] = useState<ApiManagedUser[]>([]);
  const [newUserName, setNewUserName] = useState('');
  const [newUserEmail, setNewUserEmail] = useState('');
  const [newUserRole, setNewUserRole] = useState('sales');
  const [newUserDept, setNewUserDept] = useState('Operasional');
  const [newUserPass, setNewUserPass] = useState('');
  const [resettingUserId, setResettingUserId] = useState<number | null>(null);
  const [resetPassValue, setResetPassValue] = useState('');

  // Audit filters
  const [auditSearch, setAuditSearch] = useState('');
  const [auditModuleFilter, setAuditModuleFilter] = useState('all');
  const [auditRoleFilter, setAuditRoleFilter] = useState('all');

  // Executive Report state
  const [report, setReport] = useState<ApiExecutiveReport | null>(null);

  // Stock Movements & Opname state
  const [movements, setMovements] = useState<ApiStockMovement[]>([]);
  const [movementProducts, setMovementProducts] = useState<ApiProduct[]>([]);
  const [movementType, setMovementType] = useState<'inbound' | 'outbound'>('inbound');
  const [selectedProductId, setSelectedProductId] = useState<string>('');
  const [movementQty, setMovementQty] = useState<string>('10');
  const [movementNotes, setMovementNotes] = useState<string>('');

  const loadData = useCallback(async () => {
    setError(null);
    setLoading(true);
    try {
      if (tab === 'products') {
        const params = new URLSearchParams({
          page: String(productPage),
          per_page: '12',
          ...(productSearch ? { search: productSearch } : {}),
          ...(showTrashed ? { trashed: '1' } : {}),
        });
        const res = await api.getProducts(params);
        setProducts(res.data);
        setProductLastPage(res.last_page);
        setProductTotal(res.total);
      } else if (tab === 'approvals') {
        const params = new URLSearchParams({
          per_page: '20',
          status: approvalStatus,
        });
        const res = await api.getApprovals(params);
        setApprovals(res.data);
      } else if (tab === 'audit') {
        const params = new URLSearchParams({
          page: String(auditPage),
          per_page: '15',
          ...(auditSearch ? { search: auditSearch } : {}),
          ...(auditModuleFilter !== 'all' ? { module: auditModuleFilter } : {}),
          ...(auditRoleFilter !== 'all' ? { actor_role: auditRoleFilter } : {}),
        });
        const res = await api.getAuditLogs(params);
        setAuditLogs(res.data);
        setAuditLastPage(res.last_page);
      } else if (tab === 'backups') {
        const res = await api.getBackups();
        setBackups(res.backups);
      } else if (tab === 'users') {
        const res = await api.getUsers();
        setManagedUsers(res.users);
      } else if (tab === 'payments') {
        const params = new URLSearchParams({
          per_page: '20',
          direction: paymentDirection,
        });
        const res = await api.getPayments(params);
        setPayments(res.data);
        setPaymentSummary(res.summary);
      } else if (tab === 'reports') {
        const res = await api.getExecutiveReport();
        setReport(res);
      } else if (tab === 'suppliers') {
        const res = await api.getSuppliers();
        setSuppliers(res.suppliers);
      } else if (tab === 'customers') {
        const res = await api.getCustomers();
        setCustomers(res.customers);
      } else if (tab === 'movements' || tab === 'opname') {
        const typeParam = tab === 'opname' ? 'opname' : 'all';
        const [movRes, prodRes] = await Promise.all([
          api.getStockMovements(new URLSearchParams({ per_page: '20', movement_type: typeParam })),
          api.getProducts(new URLSearchParams({ per_page: '100' })),
        ]);
        setMovements(movRes.data);
        setMovementProducts(prodRes.data);
        if (!selectedProductId && prodRes.data.length > 0) {
          setSelectedProductId(String(prodRes.data[0].id));
        }
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Gagal memuat data.');
    } finally {
      setLoading(false);
    }
  }, [
    tab,
    productPage,
    productSearch,
    showTrashed,
    approvalStatus,
    auditPage,
    auditSearch,
    auditModuleFilter,
    auditRoleFilter,
    paymentDirection,
  ]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const handleCreateApproval = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setNotice(null);
    try {
      await api.createApproval({
        type: newType,
        title: newTitle,
        partner_name: newPartner,
        warehouse_id: 'cikarang',
        amount: Number(newAmount),
        units: Number(newUnits),
        submit_now: true,
      });
      setNewTitle('');
      setNewPartner('');
      setNotice('Pengajuan berhasil dibuat dan dikirim untuk persetujuan.');
      loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Gagal membuat pengajuan.');
    }
  };

  const handleReview = async (id: number, approve: boolean, customNote?: string) => {
    setError(null);
    setNotice(null);
    try {
      if (approve) {
        await api.approveRequest(id, 'Disetujui melalui StockFlow Enterprise.');
        setNotice('Pengajuan disetujui & tercatat di audit trail.');
      } else {
        const note = (customNote ?? '').trim() || 'Ditolak saat peninjauan.';
        await api.rejectRequest(id, note);
        setRejectingId(null);
        setRejectReason('');
        setNotice('Pengajuan ditolak & tercatat di audit trail.');
      }
      loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Gagal memproses persetujuan.');
    }
  };

  const handleVerifyChain = async () => {
    setError(null);
    try {
      const res = await api.verifyAuditChain();
      setChainResult(res);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Gagal memverifikasi rantai audit.');
    }
  };

  const handleCreateBackup = async () => {
    setError(null);
    setNotice(null);
    try {
      const res = await api.createBackup();
      setNotice(`Backup PostgreSQL dibuat: ${res.filename} (SHA-256: ${res.sha256?.slice(0, 12)}...)`);
      loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Gagal membuat backup.');
    }
  };

  const handleVerifyBackup = async (filename: string) => {
    setError(null);
    setNotice(null);
    try {
      const res = await api.verifyBackup(filename);
      if (res.valid) {
        setNotice(`Integritas ${res.filename} VALID (SHA-256 cocok).`);
      } else {
        setError(`Integritas ${res.filename} TIDAK VALID! Checksum tidak cocok.`);
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Gagal memverifikasi backup.');
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <p className="text-xs font-medium text-blue-700">
            Backend Laravel 12 + PostgreSQL 17 · Peran: {apiUser.role_label}
          </p>
          <h1 className="font-display text-2xl font-semibold text-slate-900 mt-0.5">
            {tab === 'products' && 'Katalog Produk (Paginasi Server & Soft-Delete)'}
            {tab === 'suppliers' && 'Direktori Mitra Supplier & Posisi Hutang (AP)'}
            {tab === 'customers' && 'Direktori Pelanggan Grosir & Posisi Piutang (AR)'}
            {tab === 'movements' && 'Penerimaan & Pengiriman Barang (Inbound / Outbound)'}
            {tab === 'opname' && 'Stock Opname & Penyesuaian Stok Fisik'}
            {tab === 'approvals' && 'Alur Persetujuan Bisnis (Maker-Checker)'}
            {tab === 'payments' && 'Pembayaran & Posisi Piutang / Hutang (AR/AP)'}
            {tab === 'reports' && 'Laporan Eksekutif Valuasi & Operasional'}
            {tab === 'users' && 'Manajemen Akun Pengguna & Keamanan Akses'}
            {tab === 'audit' && 'Jejak Audit Anti-Manipulasi (Hash-Chained)'}
            {tab === 'backups' && 'Pemulihan Bencana & Backup PostgreSQL'}
          </h1>
        </div>
        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={loadData}
            className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-2 text-xs font-medium text-slate-700 hover:bg-slate-50"
          >
            <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
            <span>Muat Ulang</span>
          </button>
          <button
            type="button"
            onClick={onBackToDashboard}
            className="rounded-lg bg-slate-900 px-3.5 py-2 text-xs font-semibold text-white hover:bg-slate-800"
          >
            Kembali ke Dashboard
          </button>
        </div>
      </div>

      {error && (
        <div className="flex items-start gap-2.5 rounded-lg border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-800">
          <AlertTriangle className="h-4 w-4 shrink-0 mt-0.5 text-rose-600" />
          <span>{error}</span>
        </div>
      )}

      {notice && (
        <div className="flex items-start gap-2.5 rounded-lg border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
          <CheckCircle2 className="h-4 w-4 shrink-0 mt-0.5 text-emerald-600" />
          <span>{notice}</span>
        </div>
      )}

      {/* PRODUCTS TAB */}
      {tab === 'products' && (
        <div className="bg-white border border-slate-200 rounded-xl p-5 space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div className="relative flex-1 min-w-[220px] max-w-md">
              <Search className="h-4 w-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={productSearch}
                onChange={(e) => {
                  setProductSearch(e.target.value);
                  setProductPage(1);
                }}
                placeholder="Cari SKU, nama produk, atau supplier..."
                className="w-full h-9 rounded-lg border border-slate-200 pl-9 pr-3 text-sm"
              />
            </div>

            <label className="inline-flex items-center gap-2 text-xs font-medium text-slate-700 cursor-pointer">
              <input
                type="checkbox"
                checked={showTrashed}
                onChange={(e) => {
                  setShowTrashed(e.target.checked);
                  setProductPage(1);
                }}
                className="rounded border-slate-300"
              />
              <span>Tampilkan Arsip Terhapus (Soft-Deleted)</span>
            </label>

            {apiUser.permissions.produk === 'full' && (
              <button
                type="button"
                onClick={() => setImportOpen((v) => !v)}
                className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50"
              >
                <Plus className="h-3.5 w-3.5" />
                <span>Impor Massal CSV</span>
              </button>
            )}
          </div>

          {importOpen && apiUser.permissions.produk === 'full' && (
            <div className="rounded-lg border border-blue-200 bg-blue-50/50 p-3.5 space-y-2.5">
              <div className="flex items-center justify-between">
                <p className="text-xs font-semibold text-slate-900">
                  Impor Massal Produk via CSV (Validasi Otomatis Per Baris)
                </p>
                <button
                  type="button"
                  onClick={() => setImportOpen(false)}
                  className="text-xs text-slate-500 hover:text-slate-700"
                >
                  Tutup
                </button>
              </div>
              <textarea
                rows={4}
                value={csvText}
                onChange={(e) => setCsvText(e.target.value)}
                className="w-full rounded-lg border border-slate-200 bg-white p-2.5 font-mono text-[11px]"
              />
              <button
                type="button"
                onClick={async () => {
                  setError(null);
                  setNotice(null);
                  try {
                    const res = await api.importProductsCsv(csvText);
                    setNotice(res.message);
                    if (res.imported > 0) loadData();
                  } catch (err) {
                    setError(err instanceof Error ? err.message : 'Gagal impor CSV');
                  }
                }}
                className="rounded-lg bg-blue-700 px-3.5 py-1.5 text-xs font-semibold text-white hover:bg-blue-800"
              >
                Proses Impor CSV
              </button>
            </div>
          )}

          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs border-collapse">
              <thead>
                <tr className="border-b border-slate-200 text-slate-500">
                  <th className="py-2.5 px-3">SKU</th>
                  <th className="py-2.5 px-3">Nama Produk</th>
                  <th className="py-2.5 px-3">Gudang</th>
                  <th className="py-2.5 px-3 text-right">Stok</th>
                  <th className="py-2.5 px-3 text-right">Harga</th>
                  <th className="py-2.5 px-3 text-right">Aksi</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {products.map((p) => (
                  <tr key={p.id} className="hover:bg-slate-50">
                    <td className="py-2.5 px-3 font-mono font-semibold text-slate-800">{p.sku}</td>
                    <td className="py-2.5 px-3">
                      <div className="font-medium text-slate-900">{p.name}</div>
                      <div className="text-[11px] text-slate-500">{p.category}</div>
                    </td>
                    <td className="py-2.5 px-3 text-slate-600">{p.warehouse?.name ?? p.warehouse_id}</td>
                    <td className="py-2.5 px-3 text-right font-mono">
                      <span className={p.stock_qty <= p.min_stock ? 'text-rose-700 font-semibold' : ''}>
                        {p.stock_qty} {p.unit}
                      </span>
                    </td>
                    <td className="py-2.5 px-3 text-right font-mono">
                      Rp {Number(p.unit_price).toLocaleString('id-ID')}
                    </td>
                    <td className="py-2.5 px-3 text-right">
                      {apiUser.permissions.produk === 'full' ? (
                        showTrashed ? (
                          <button
                            type="button"
                            onClick={async () => {
                              await api.restoreProduct(p.id);
                              setNotice(`Produk ${p.sku} berhasil dipulihkan.`);
                              loadData();
                            }}
                            className="inline-flex items-center gap-1 rounded border border-emerald-200 bg-emerald-50 px-2 py-1 text-[11px] font-medium text-emerald-700 hover:bg-emerald-100"
                          >
                            <RotateCcw className="h-3 w-3" /> Pulihkan
                          </button>
                        ) : (
                          <button
                            type="button"
                            onClick={async () => {
                              await api.softDeleteProduct(p.id);
                              setNotice(`Produk ${p.sku} dipindahkan ke arsip pemulihan.`);
                              loadData();
                            }}
                            className="inline-flex items-center gap-1 rounded border border-rose-200 bg-rose-50 px-2 py-1 text-[11px] font-medium text-rose-700 hover:bg-rose-100"
                          >
                            <Trash2 className="h-3 w-3" /> Arsipkan
                          </button>
                        )
                      ) : (
                        <span className="text-slate-400">Hanya Lihat</span>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <div className="flex items-center justify-between pt-2 border-t border-slate-100 text-xs text-slate-600">
            <span>Total {productTotal} SKU terindeks di PostgreSQL</span>
            <div className="flex items-center gap-2">
              <button
                type="button"
                disabled={productPage <= 1}
                onClick={() => setProductPage((p) => p - 1)}
                className="rounded border border-slate-200 px-2.5 py-1 disabled:opacity-40"
              >
                Sebelumnya
              </button>
              <span className="font-mono">
                Hal {productPage} / {productLastPage}
              </span>
              <button
                type="button"
                disabled={productPage >= productLastPage}
                onClick={() => setProductPage((p) => p + 1)}
                className="rounded border border-slate-200 px-2.5 py-1 disabled:opacity-40"
              >
                Berikutnya
              </button>
            </div>
          </div>
        </div>
      )}

      {/* SUPPLIERS TAB */}
      {tab === 'suppliers' && (
        <div className="bg-white border border-slate-200 rounded-xl p-5 overflow-x-auto">
          <div className="mb-4">
            <h2 className="text-sm font-semibold text-slate-900">Daftar Mitra Pemasok (Live PostgreSQL)</h2>
            <p className="text-xs text-slate-500 mt-0.5">
              Agregasi jumlah SKU pasokan, stok menipis yang perlu PO, dan sisa tagihan hutang supplier.
            </p>
          </div>
          <table className="w-full text-left text-xs border-collapse">
            <thead>
              <tr className="border-b border-slate-200 text-slate-500">
                <th className="py-2.5 px-3">Nama Supplier</th>
                <th className="py-2.5 px-3 text-right">SKU Pasokan</th>
                <th className="py-2.5 px-3 text-right">Total Unit di Gudang</th>
                <th className="py-2.5 px-3 text-right">SKU Menipis (Perlu PO)</th>
                <th className="py-2.5 px-3 text-right">Hutang Berjalan (AP)</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {suppliers.map((s) => (
                <tr key={s.name} className="hover:bg-slate-50">
                  <td className="py-2.5 px-3 font-medium text-slate-900">{s.name}</td>
                  <td className="py-2.5 px-3 text-right font-mono">{s.sku_count}</td>
                  <td className="py-2.5 px-3 text-right font-mono">
                    {s.total_units.toLocaleString('id-ID')}
                  </td>
                  <td className="py-2.5 px-3 text-right font-mono">
                    <span className={s.low_stock_sku > 0 ? 'text-amber-700 font-semibold' : 'text-slate-500'}>
                      {s.low_stock_sku} SKU
                    </span>
                  </td>
                  <td className="py-2.5 px-3 text-right font-mono font-semibold text-slate-900">
                    Rp {s.outstanding_ap.toLocaleString('id-ID')}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* CUSTOMERS TAB */}
      {tab === 'customers' && (
        <div className="bg-white border border-slate-200 rounded-xl p-5 overflow-x-auto">
          <div className="mb-4">
            <h2 className="text-sm font-semibold text-slate-900">Daftar Pelanggan Grosir &amp; B2B (Live PostgreSQL)</h2>
            <p className="text-xs text-slate-500 mt-0.5">
              Ringkasan total tagihan, pembayaran masuk, sisa piutang (AR), dan status faktur jatuh tempo per pelanggan.
            </p>
          </div>
          <table className="w-full text-left text-xs border-collapse">
            <thead>
              <tr className="border-b border-slate-200 text-slate-500">
                <th className="py-2.5 px-3">Nama Pelanggan</th>
                <th className="py-2.5 px-3 text-right">Faktur</th>
                <th className="py-2.5 px-3 text-right">Total Tagihan</th>
                <th className="py-2.5 px-3 text-right">Sudah Dibayar</th>
                <th className="py-2.5 px-3 text-right">Sisa Piutang (AR)</th>
                <th className="py-2.5 px-3 text-right">Jatuh Tempo</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {customers.map((c) => (
                <tr key={c.name} className="hover:bg-slate-50">
                  <td className="py-2.5 px-3 font-medium text-slate-900">{c.name}</td>
                  <td className="py-2.5 px-3 text-right font-mono">{c.invoice_count}</td>
                  <td className="py-2.5 px-3 text-right font-mono">
                    Rp {c.total_billed.toLocaleString('id-ID')}
                  </td>
                  <td className="py-2.5 px-3 text-right font-mono text-emerald-700">
                    Rp {c.total_paid.toLocaleString('id-ID')}
                  </td>
                  <td className="py-2.5 px-3 text-right font-mono font-semibold text-slate-900">
                    Rp {c.outstanding_ar.toLocaleString('id-ID')}
                  </td>
                  <td className="py-2.5 px-3 text-right font-mono">
                    <span className={c.overdue_count > 0 ? 'text-rose-700 font-semibold' : 'text-slate-500'}>
                      {c.overdue_count} Overdue
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* MOVEMENTS & OPNAME TABS */}
      {(tab === 'movements' || tab === 'opname') && (
        <div className="space-y-5">
          <form
            onSubmit={async (e) => {
              e.preventDefault();
              setError(null);
              setNotice(null);
              try {
                const mType = tab === 'opname' ? 'opname' : movementType;
                const res = await api.createStockMovement({
                  movement_type: mType,
                  product_id: Number(selectedProductId),
                  qty: Number(movementQty),
                  notes: movementNotes || undefined,
                });
                setMovementNotes('');
                setNotice(
                  `Tercatat ${res.reference_no}: stok ${res.product?.sku ?? ''} berubah dari ${res.qty_before} menjadi ${res.qty_after}.`
                );
                loadData();
              } catch (err) {
                setError(err instanceof Error ? err.message : 'Gagal mencatat pergerakan stok.');
              }
            }}
            className="bg-white border border-slate-200 rounded-xl p-5 space-y-3"
          >
            <h2 className="text-sm font-semibold text-slate-900 flex items-center gap-2">
              <Plus className="h-4 w-4 text-blue-700" />
              <span>
                {tab === 'opname'
                  ? 'Input Hasil Hitung Fisik (Stock Opname)'
                  : 'Catat Penerimaan (Inbound) / Pengiriman (Outbound)'}
              </span>
            </h2>
            <div className="grid grid-cols-1 sm:grid-cols-6 gap-3">
              {tab === 'movements' && (
                <select
                  value={movementType}
                  onChange={(e) => setMovementType(e.target.value as 'inbound' | 'outbound')}
                  className="h-9 rounded-lg border border-slate-200 px-2.5 text-xs"
                >
                  <option value="inbound">Barang Masuk (Inbound / GRN)</option>
                  <option value="outbound">Barang Keluar (Outbound / DO)</option>
                </select>
              )}
              <select
                value={selectedProductId}
                onChange={(e) => setSelectedProductId(e.target.value)}
                className={`${tab === 'opname' ? 'sm:col-span-3' : 'sm:col-span-2'} h-9 rounded-lg border border-slate-200 px-2.5 text-xs`}
              >
                {movementProducts.map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.sku} · {p.name} (Stok: {p.stock_qty} {p.unit})
                  </option>
                ))}
              </select>
              <input
                required
                type="number"
                min={tab === 'opname' ? 0 : 1}
                value={movementQty}
                onChange={(e) => setMovementQty(e.target.value)}
                placeholder={tab === 'opname' ? 'Stok fisik aktual' : 'Jumlah unit'}
                className="h-9 rounded-lg border border-slate-200 px-3 text-xs"
              />
              <input
                value={movementNotes}
                onChange={(e) => setMovementNotes(e.target.value)}
                placeholder={tab === 'opname' ? 'Catatan selisih opname...' : 'No. PO / Surat Jalan...'}
                className="h-9 rounded-lg border border-slate-200 px-3 text-xs"
              />
              <button
                type="submit"
                className="rounded-lg bg-blue-700 px-3.5 h-9 text-xs font-semibold text-white hover:bg-blue-800"
              >
                Simpan &amp; Update Stok
              </button>
            </div>
          </form>

          <div className="bg-white border border-slate-200 rounded-xl p-5 overflow-x-auto">
            <h2 className="text-sm font-semibold text-slate-900 mb-3">
              {tab === 'opname' ? 'Riwayat Stock Opname' : 'Riwayat Penerimaan & Pengiriman'}
            </h2>
            <table className="w-full text-left text-xs border-collapse">
              <thead>
                <tr className="border-b border-slate-200 text-slate-500">
                  <th className="py-2.5 px-3">Referensi</th>
                  <th className="py-2.5 px-3">Jenis</th>
                  <th className="py-2.5 px-3">Produk</th>
                  <th className="py-2.5 px-3 text-right">Awal</th>
                  <th className="py-2.5 px-3 text-right">Perubahan</th>
                  <th className="py-2.5 px-3 text-right">Akhir</th>
                  <th className="py-2.5 px-3">Catatan</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {movements.length === 0 ? (
                  <tr>
                    <td colSpan={7} className="py-8 text-center text-slate-500">
                      Belum ada catatan pergerakan stok. Gunakan form di atas untuk mencatat.
                    </td>
                  </tr>
                ) : (
                  movements.map((m) => (
                    <tr key={m.id} className="hover:bg-slate-50">
                      <td className="py-2.5 px-3 font-mono font-semibold">{m.reference_no}</td>
                      <td className="py-2.5 px-3">
                        <span
                          className={`inline-flex rounded px-2 py-0.5 text-[11px] font-medium ${
                            m.movement_type === 'inbound'
                              ? 'bg-emerald-100 text-emerald-800'
                              : m.movement_type === 'outbound'
                              ? 'bg-amber-100 text-amber-800'
                              : 'bg-blue-100 text-blue-800'
                          }`}
                        >
                          {m.movement_type === 'inbound'
                            ? 'Masuk'
                            : m.movement_type === 'outbound'
                            ? 'Keluar'
                            : 'Opname'}
                        </span>
                      </td>
                      <td className="py-2.5 px-3">
                        <span className="font-mono font-medium">{m.product?.sku}</span> · {m.product?.name}
                      </td>
                      <td className="py-2.5 px-3 text-right font-mono">{m.qty_before}</td>
                      <td
                        className={`py-2.5 px-3 text-right font-mono font-semibold ${
                          m.qty_change >= 0 ? 'text-emerald-700' : 'text-rose-700'
                        }`}
                      >
                        {m.qty_change >= 0 ? `+${m.qty_change}` : m.qty_change}
                      </td>
                      <td className="py-2.5 px-3 text-right font-mono font-semibold">{m.qty_after}</td>
                      <td className="py-2.5 px-3 text-slate-600">{m.notes ?? '-'}</td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* APPROVALS TAB */}
      {tab === 'approvals' && (
        <div className="space-y-5">
          {apiUser.role !== 'owner' && apiUser.role !== 'finance' && (
            <form
              onSubmit={handleCreateApproval}
              className="bg-white border border-slate-200 rounded-xl p-5 space-y-3"
            >
              <h2 className="text-sm font-semibold text-slate-900 flex items-center gap-2">
                <Plus className="h-4 w-4 text-blue-700" />
                <span>Buat Pengajuan Baru (Maker-Checker: Pembuat Tidak Bisa Menyetujui Sendiri)</span>
              </h2>
              <div className="grid grid-cols-1 sm:grid-cols-5 gap-3">
                <select
                  value={newType}
                  onChange={(e) => setNewType(e.target.value as 'po' | 'transfer' | 'retur')}
                  className="h-9 rounded-lg border border-slate-200 px-2.5 text-xs"
                >
                  {apiUser.role !== 'admin_gudang' && apiUser.role !== 'sales' && (
                    <option value="po">Purchase Order (PO)</option>
                  )}
                  {apiUser.role !== 'purchasing' && apiUser.role !== 'sales' && (
                    <option value="transfer">Transfer Gudang</option>
                  )}
                  {apiUser.role !== 'purchasing' && (
                    <option value="retur">Retur Barang</option>
                  )}
                </select>
                <input
                  required
                  value={newTitle}
                  onChange={(e) => setNewTitle(e.target.value)}
                  placeholder="Judul pengajuan..."
                  className="sm:col-span-2 h-9 rounded-lg border border-slate-200 px-3 text-xs"
                />
                <input
                  required
                  value={newPartner}
                  onChange={(e) => setNewPartner(e.target.value)}
                  placeholder="Supplier / Mitra..."
                  className="h-9 rounded-lg border border-slate-200 px-3 text-xs"
                />
                <div className="flex gap-2">
                  <input
                    required
                    type="number"
                    value={newAmount}
                    onChange={(e) => setNewAmount(e.target.value)}
                    placeholder="Nilai Rp"
                    className="w-full h-9 rounded-lg border border-slate-200 px-2.5 text-xs"
                  />
                  <button
                    type="submit"
                    className="shrink-0 rounded-lg bg-blue-700 px-3.5 text-xs font-semibold text-white hover:bg-blue-800"
                  >
                    Ajukan
                  </button>
                </div>
              </div>
            </form>
          )}

          <div className="bg-white border border-slate-200 rounded-xl p-5 space-y-4">
            <div className="flex items-center justify-between gap-3">
              <h2 className="text-sm font-semibold text-slate-900">Daftar Pengajuan Persetujuan</h2>
              <select
                value={approvalStatus}
                onChange={(e) => setApprovalStatus(e.target.value)}
                className="h-8 rounded-lg border border-slate-200 px-2.5 text-xs"
              >
                <option value="all">Semua Status</option>
                <option value="pending_approval">Menunggu Persetujuan</option>
                <option value="approved">Disetujui</option>
                <option value="rejected">Ditolak</option>
                <option value="draft">Draft</option>
              </select>
            </div>

            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs border-collapse">
                <thead>
                  <tr className="border-b border-slate-200 text-slate-500">
                    <th className="py-2.5 px-3">Kode</th>
                    <th className="py-2.5 px-3">Pengajuan</th>
                    <th className="py-2.5 px-3">Pemohon</th>
                    <th className="py-2.5 px-3 text-right">Nilai</th>
                    <th className="py-2.5 px-3">Status</th>
                    <th className="py-2.5 px-3 text-right">Tindakan</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {approvals.map((item) => (
                    <React.Fragment key={item.id}>
                    <tr className="hover:bg-slate-50">
                      <td className="py-2.5 px-3 font-mono font-semibold">{item.code}</td>
                      <td className="py-2.5 px-3">
                        <div className="font-medium text-slate-900">{item.title}</div>
                        <div className="text-[11px] text-slate-500">{item.partner_name}</div>
                      </td>
                      <td className="py-2.5 px-3">
                        <div>{item.requester?.name}</div>
                        <div className="text-[11px] text-slate-500">{item.requester?.role_label}</div>
                      </td>
                      <td className="py-2.5 px-3 text-right font-mono">
                        Rp {Number(item.amount).toLocaleString('id-ID')}
                      </td>
                      <td className="py-2.5 px-3">
                        <span
                          className={`inline-flex rounded-full px-2 py-0.5 text-[11px] font-medium ${
                            item.status === 'approved'
                              ? 'bg-emerald-100 text-emerald-800'
                              : item.status === 'rejected'
                              ? 'bg-rose-100 text-rose-800'
                              : item.status === 'pending_approval'
                              ? 'bg-amber-100 text-amber-800'
                              : 'bg-slate-100 text-slate-700'
                          }`}
                        >
                          {item.status}
                        </span>
                      </td>
                      <td className="py-2.5 px-3 text-right">
                        <div className="inline-flex items-center justify-end gap-1.5">
                        {item.attachment_name ? (
                          <button
                            type="button"
                            onClick={() => api.downloadApprovalAttachment(item.id, item.attachment_name || 'lampiran.pdf')}
                            title={`Unduh Lampiran: ${item.attachment_name}`}
                            className="inline-flex items-center gap-1 rounded border border-blue-200 bg-blue-50 px-2 py-1 text-[11px] font-medium text-blue-700 hover:bg-blue-100"
                          >
                            <HardDriveDownload className="h-3 w-3" /> Lampiran
                          </button>
                        ) : (
                          <label className="inline-flex items-center gap-1 rounded border border-slate-200 bg-white px-2 py-1 text-[11px] font-medium text-slate-700 hover:bg-slate-50 cursor-pointer">
                            <span>+ Lampiran</span>
                            <input
                              type="file"
                              accept=".pdf,.jpg,.jpeg,.png"
                              className="hidden"
                              onChange={async (e) => {
                                const file = e.target.files?.[0];
                                if (!file) return;
                                setError(null);
                                try {
                                  const res = await api.uploadApprovalAttachment(item.id, file);
                                  setNotice(`${item.code}: ${res.message}`);
                                  loadData();
                                } catch (err) {
                                  setError(err instanceof Error ? err.message : 'Gagal unggah lampiran');
                                }
                              }}
                            />
                          </label>
                        )}
                        <button
                          type="button"
                          onClick={async () => {
                            if (openCommentId === item.id) {
                              setOpenCommentId(null);
                              return;
                            }
                            setOpenCommentId(item.id);
                            setNewComment('');
                            try {
                              const res = await api.getApprovalComments(item.id);
                              setApprovalComments(res.comments);
                            } catch {
                              setApprovalComments([]);
                            }
                          }}
                          title="Diskusi / Komentar Dokumen"
                          className="inline-flex items-center gap-1 rounded border border-slate-200 bg-white px-2 py-1 text-[11px] font-medium text-slate-700 hover:bg-slate-50"
                        >
                          <MessageSquare className="h-3 w-3" /> Komentar
                        </button>
                        {item.status === 'pending_approval' ? (
                          (() => {
                            const roleCanApprove =
                              apiUser.role === 'super_admin' ||
                              apiUser.role === 'owner' ||
                              (apiUser.role === 'admin_gudang' && item.type === 'transfer') ||
                              (apiUser.role === 'finance' && item.type === 'retur');
                            const isSelf = Number(item.requested_by) === Number(apiUser.id);

                            if (roleCanApprove && !isSelf) {
                              if (rejectingId === item.id) {
                                return (
                                  <div className="inline-flex items-center gap-1.5">
                                    <input
                                      type="text"
                                      value={rejectReason}
                                      onChange={(e) => setRejectReason(e.target.value)}
                                      placeholder="Alasan penolakan..."
                                      className="h-7 w-40 rounded border border-slate-300 px-2 text-[11px]"
                                    />
                                    <button
                                      type="button"
                                      onClick={() => handleReview(item.id, false, rejectReason)}
                                      className="rounded bg-rose-600 px-2 py-1 text-[11px] font-semibold text-white hover:bg-rose-700"
                                    >
                                      Kirim
                                    </button>
                                    <button
                                      type="button"
                                      onClick={() => {
                                        setRejectingId(null);
                                        setRejectReason('');
                                      }}
                                      className="rounded border border-slate-200 px-2 py-1 text-[11px] text-slate-600"
                                    >
                                      Batal
                                    </button>
                                  </div>
                                );
                              }

                              return (
                                <div className="inline-flex items-center gap-1.5">
                                  <button
                                    type="button"
                                    onClick={() => handleReview(item.id, true)}
                                    className="inline-flex items-center gap-1 rounded bg-emerald-600 px-2 py-1 text-[11px] font-semibold text-white hover:bg-emerald-700"
                                  >
                                    <CheckCircle2 className="h-3 w-3" /> Setujui
                                  </button>
                                  <button
                                    type="button"
                                    onClick={() => {
                                      setRejectingId(item.id);
                                      setRejectReason('');
                                    }}
                                    className="inline-flex items-center gap-1 rounded bg-rose-600 px-2 py-1 text-[11px] font-semibold text-white hover:bg-rose-700"
                                  >
                                    <XCircle className="h-3 w-3" /> Tolak
                                  </button>
                                </div>
                              );
                            }

                            return (
                              <span className="text-slate-400">
                                {isSelf ? 'Menunggu Approver' : 'Menunggu Wewenang'}
                              </span>
                            );
                          })()
                        ) : (
                          <span className="text-slate-400">
                            {item.approver ? `Oleh ${item.approver.name}` : '-'}
                          </span>
                        )}
                        </div>
                      </td>
                    </tr>
                    {openCommentId === item.id && (
                      <tr className="bg-slate-50/80">
                        <td colSpan={6} className="px-4 py-3">
                          <div className="space-y-2.5">
                            <p className="text-[11px] font-semibold text-slate-800">
                              Catatan &amp; Diskusi Dokumen ({item.code})
                            </p>
                            {approvalComments.length === 0 ? (
                              <p className="text-[11px] text-slate-500">Belum ada komentar pada pengajuan ini.</p>
                            ) : (
                              <div className="space-y-1.5 max-h-40 overflow-y-auto">
                                {approvalComments.map((c) => (
                                  <div key={c.id} className="rounded-lg border border-slate-200 bg-white px-3 py-2 text-[11px]">
                                    <div className="flex items-center justify-between text-slate-500">
                                      <span className="font-semibold text-slate-800">
                                        {c.user?.name ?? 'User'} ({c.user?.role_label ?? '-'})
                                      </span>
                                      <span className="font-mono text-[10px]">{c.created_at.slice(0, 16).replace('T', ' ')}</span>
                                    </div>
                                    <p className="mt-1 text-slate-700">{c.comment}</p>
                                  </div>
                                ))}
                              </div>
                            )}
                            <form
                              onSubmit={async (e) => {
                                e.preventDefault();
                                if (!newComment.trim()) return;
                                try {
                                  const created = await api.addApprovalComment(item.id, newComment.trim());
                                  setApprovalComments((prev) => [...prev, created]);
                                  setNewComment('');
                                } catch (err) {
                                  setError(err instanceof Error ? err.message : 'Gagal mengirim komentar');
                                }
                              }}
                              className="flex gap-2"
                            >
                              <input
                                type="text"
                                required
                                value={newComment}
                                onChange={(e) => setNewComment(e.target.value)}
                                placeholder="Tulis catatan atau komentar untuk dokumen ini..."
                                className="flex-1 h-8 rounded-lg border border-slate-200 bg-white px-2.5 text-xs focus:border-blue-500 focus:outline-none"
                              />
                              <button
                                type="submit"
                                className="rounded-lg bg-blue-700 px-3 h-8 text-xs font-semibold text-white hover:bg-blue-800"
                              >
                                Kirim
                              </button>
                            </form>
                          </div>
                        </td>
                      </tr>
                    )}
                    </React.Fragment>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      )}

      {/* USERS TAB (SUPER ADMIN) */}
      {tab === 'users' && (
        <div className="space-y-5">
          <form
            onSubmit={async (e) => {
              e.preventDefault();
              setError(null);
              setNotice(null);
              try {
                const created = await api.createUser({
                  name: newUserName,
                  email: newUserEmail,
                  role: newUserRole,
                  department: newUserDept,
                  password: newUserPass,
                });
                setNewUserName('');
                setNewUserEmail('');
                setNewUserPass('');
                setNotice(`Akun baru ${created.email} (${created.role_label}) berhasil dibuat.`);
                loadData();
              } catch (err) {
                setError(err instanceof Error ? err.message : 'Gagal membuat akun pengguna.');
              }
            }}
            className="bg-white border border-slate-200 rounded-xl p-5 space-y-3"
          >
            <h2 className="text-sm font-semibold text-slate-900 flex items-center gap-2">
              <Plus className="h-4 w-4 text-blue-700" />
              <span>Tambah Akun Pengguna Baru (RBAC)</span>
            </h2>
            <div className="grid grid-cols-1 sm:grid-cols-6 gap-3">
              <input
                required
                value={newUserName}
                onChange={(e) => setNewUserName(e.target.value)}
                placeholder="Nama lengkap..."
                className="h-9 rounded-lg border border-slate-200 px-3 text-xs"
              />
              <input
                required
                type="email"
                value={newUserEmail}
                onChange={(e) => setNewUserEmail(e.target.value)}
                placeholder="email@stockflow.id"
                className="h-9 rounded-lg border border-slate-200 px-3 text-xs"
              />
              <select
                value={newUserRole}
                onChange={(e) => setNewUserRole(e.target.value)}
                className="h-9 rounded-lg border border-slate-200 px-2.5 text-xs"
              >
                <option value="admin_gudang">Admin Gudang</option>
                <option value="purchasing">Purchasing</option>
                <option value="sales">Sales</option>
                <option value="finance">Finance</option>
                <option value="owner">Owner / Director</option>
                <option value="super_admin">Super Admin</option>
              </select>
              <input
                required
                value={newUserDept}
                onChange={(e) => setNewUserDept(e.target.value)}
                placeholder="Departemen..."
                className="h-9 rounded-lg border border-slate-200 px-3 text-xs"
              />
              <input
                required
                type="password"
                minLength={8}
                value={newUserPass}
                onChange={(e) => setNewUserPass(e.target.value)}
                placeholder="Password min 8 kar..."
                className="h-9 rounded-lg border border-slate-200 px-3 text-xs"
              />
              <button
                type="submit"
                className="rounded-lg bg-blue-700 px-3.5 h-9 text-xs font-semibold text-white hover:bg-blue-800"
              >
                Buat Akun
              </button>
            </div>
          </form>

          <div className="bg-white border border-slate-200 rounded-xl p-5 overflow-x-auto space-y-4">
            <div>
              <h2 className="text-sm font-semibold text-slate-900">Daftar Akun Pengguna RBAC (PostgreSQL)</h2>
              <p className="text-xs text-slate-500 mt-0.5">
                Aktifkan/nonaktifkan akun, reset kata sandi, atau buka kunci akun setelah 5x salah kata sandi.
              </p>
            </div>
            <table className="w-full text-left text-xs border-collapse">
              <thead>
                <tr className="border-b border-slate-200 text-slate-500">
                  <th className="py-2.5 px-3">Pengguna</th>
                  <th className="py-2.5 px-3">Peran</th>
                  <th className="py-2.5 px-3">Status Akun</th>
                  <th className="py-2.5 px-3">Keamanan / Lockout</th>
                  <th className="py-2.5 px-3">Login Terakhir</th>
                  <th className="py-2.5 px-3 text-right">Aksi</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {managedUsers.map((u) => {
                  const isSelf = Number(u.id) === Number(apiUser.id);
                  const isLocked = Boolean(u.locked_until && new Date(u.locked_until) > new Date());
                  return (
                    <tr key={u.id} className="hover:bg-slate-50">
                      <td className="py-2.5 px-3">
                        <div className="font-medium text-slate-900">{u.name}</div>
                        <div className="text-[11px] text-slate-500 font-mono">{u.email}</div>
                      </td>
                      <td className="py-2.5 px-3">
                        <div className="font-medium text-slate-800">{u.role_label}</div>
                        <div className="text-[11px] text-slate-500">{u.department}</div>
                      </td>
                      <td className="py-2.5 px-3">
                        <span
                          className={`inline-flex rounded-full px-2 py-0.5 text-[11px] font-medium ${
                            u.is_active ? 'bg-emerald-100 text-emerald-800' : 'bg-rose-100 text-rose-800'
                          }`}
                        >
                          {u.is_active ? 'Aktif' : 'Nonaktif'}
                        </span>
                      </td>
                      <td className="py-2.5 px-3">
                        {isLocked ? (
                          <span className="text-rose-700 font-semibold">
                            Terkunci ({u.failed_login_attempts}x gagal)
                          </span>
                        ) : (
                          <span className="text-slate-600">
                            Normal ({u.failed_login_attempts}x gagal)
                          </span>
                        )}
                      </td>
                      <td className="py-2.5 px-3 font-mono text-[11px] text-slate-500">
                        {u.last_login_at ? u.last_login_at.slice(0, 19).replace('T', ' ') : '-'}
                      </td>
                      <td className="py-2.5 px-3 text-right space-x-1.5">
                        {resettingUserId === u.id ? (
                          <span className="inline-flex items-center gap-1">
                            <input
                              type="password"
                              minLength={8}
                              value={resetPassValue}
                              onChange={(e) => setResetPassValue(e.target.value)}
                              placeholder="Password baru..."
                              className="h-7 w-32 rounded border border-slate-300 px-2 text-[11px]"
                            />
                            <button
                              type="button"
                              onClick={async () => {
                                try {
                                  const res = await api.resetUserPassword(u.id, resetPassValue);
                                  setNotice(res.message);
                                  setResettingUserId(null);
                                  setResetPassValue('');
                                  loadData();
                                } catch (err) {
                                  setError(err instanceof Error ? err.message : 'Gagal reset password.');
                                }
                              }}
                              className="rounded bg-blue-700 px-2 py-1 text-[11px] font-semibold text-white"
                            >
                              Simpan
                            </button>
                            <button
                              type="button"
                              onClick={() => {
                                setResettingUserId(null);
                                setResetPassValue('');
                              }}
                              className="rounded border border-slate-200 px-2 py-1 text-[11px] text-slate-600"
                            >
                              Batal
                            </button>
                          </span>
                        ) : (
                          <>
                            <button
                              type="button"
                              onClick={() => {
                                setResettingUserId(u.id);
                                setResetPassValue('');
                              }}
                              className="rounded border border-slate-200 px-2 py-1 text-[11px] font-medium text-slate-700 hover:bg-slate-50"
                            >
                              Reset Password
                            </button>
                            {(isLocked || u.failed_login_attempts > 0) && (
                              <button
                                type="button"
                                onClick={async () => {
                                  await api.unlockUser(u.id);
                                  setNotice(`Kunci akun ${u.email} berhasil dibuka.`);
                                  loadData();
                                }}
                                className="rounded border border-blue-200 bg-blue-50 px-2 py-1 text-[11px] font-medium text-blue-700 hover:bg-blue-100"
                              >
                                Buka Kunci
                              </button>
                            )}
                            {!isSelf ? (
                              <button
                                type="button"
                                onClick={async () => {
                                  const res = await api.toggleUserActive(u.id);
                                  setNotice(`Akun ${res.email} sekarang ${res.is_active ? 'Aktif' : 'Nonaktif'}.`);
                                  loadData();
                                }}
                                className={`rounded px-2 py-1 text-[11px] font-semibold ${
                                  u.is_active
                                    ? 'border border-rose-200 bg-rose-50 text-rose-700 hover:bg-rose-100'
                                    : 'bg-emerald-600 text-white hover:bg-emerald-700'
                                }`}
                              >
                                {u.is_active ? 'Nonaktifkan' : 'Aktifkan'}
                              </button>
                            ) : (
                              <span className="text-slate-400">Akun Anda</span>
                            )}
                          </>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* AUDIT TAB */}
      {tab === 'audit' && (
        <div className="bg-white border border-slate-200 rounded-xl p-5 space-y-4">
          {apiUser.permissions.audit === 'none' ? (
            <div className="flex items-center gap-3 text-sm text-rose-700 py-6 justify-center">
              <Lock className="h-5 w-5" />
              <span>Akses Jejak Audit dibatasi hanya untuk Super Admin, Owner, dan Finance.</span>
            </div>
          ) : (
            <>
              <div className="flex flex-wrap items-center justify-between gap-3">
                <p className="text-xs text-slate-600">
                  Dilindungi trigger PostgreSQL (`BEFORE UPDATE OR DELETE` ditolak) &amp; HMAC-SHA256 Hash Chain.
                </p>
                <button
                  type="button"
                  onClick={handleVerifyChain}
                  className="inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-3.5 py-2 text-xs font-semibold text-white hover:bg-blue-800"
                >
                  <ShieldCheck className="h-4 w-4" />
                  <span>Verifikasi Keutuhan Rantai Hash</span>
                </button>
              </div>

              <div className="flex flex-wrap items-center gap-2.5">
                <div className="relative flex-1 min-w-[200px] max-w-sm">
                  <Search className="h-3.5 w-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="text"
                    value={auditSearch}
                    onChange={(e) => {
                      setAuditSearch(e.target.value);
                      setAuditPage(1);
                    }}
                    placeholder="Cari event, email aktor, atau ID entitas..."
                    className="w-full h-8 rounded-lg border border-slate-200 pl-8 pr-3 text-xs"
                  />
                </div>
                <select
                  value={auditModuleFilter}
                  onChange={(e) => {
                    setAuditModuleFilter(e.target.value);
                    setAuditPage(1);
                  }}
                  className="h-8 rounded-lg border border-slate-200 px-2.5 text-xs"
                >
                  <option value="all">Semua Modul</option>
                  <option value="auth">Auth</option>
                  <option value="users">Users</option>
                  <option value="produk">Produk</option>
                  <option value="persediaan">Persediaan</option>
                  <option value="pembelian">Pembelian</option>
                  <option value="pembayaran">Pembayaran</option>
                  <option value="backup">Backup</option>
                  <option value="audit">Audit</option>
                </select>
                <select
                  value={auditRoleFilter}
                  onChange={(e) => {
                    setAuditRoleFilter(e.target.value);
                    setAuditPage(1);
                  }}
                  className="h-8 rounded-lg border border-slate-200 px-2.5 text-xs"
                >
                  <option value="all">Semua Peran</option>
                  <option value="super_admin">Super Admin</option>
                  <option value="owner">Owner</option>
                  <option value="admin_gudang">Admin Gudang</option>
                  <option value="purchasing">Purchasing</option>
                  <option value="sales">Sales</option>
                  <option value="finance">Finance</option>
                </select>
              </div>

              {chainResult && (
                <div
                  className={`rounded-lg border p-3.5 text-xs flex items-center gap-2.5 ${
                    chainResult.valid
                      ? 'border-emerald-200 bg-emerald-50 text-emerald-800'
                      : 'border-rose-200 bg-rose-50 text-rose-800'
                  }`}
                >
                  {chainResult.valid ? (
                    <ShieldCheck className="h-4 w-4 shrink-0" />
                  ) : (
                    <ShieldAlert className="h-4 w-4 shrink-0" />
                  )}
                  <span>
                    {chainResult.valid
                      ? `Rantai Audit UTUH: ${chainResult.checked_count} catatan terverifikasi tanpa pemalsuan.`
                      : `Rantai Audit RUSAK di urutan #${chainResult.broken_sequence}: ${chainResult.reason}`}
                  </span>
                </div>
              )}

              <div className="overflow-x-auto">
                <table className="w-full text-left text-xs border-collapse">
                  <thead>
                    <tr className="border-b border-slate-200 text-slate-500">
                      <th className="py-2 px-2.5">#</th>
                      <th className="py-2 px-2.5">Event</th>
                      <th className="py-2 px-2.5">Aktor</th>
                      <th className="py-2 px-2.5">Modul</th>
                      <th className="py-2 px-2.5">HMAC Hash (SHA-256)</th>
                      <th className="py-2 px-2.5">Waktu (UTC)</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {auditLogs.map((log) => (
                      <tr key={log.id} className="hover:bg-slate-50">
                        <td className="py-2 px-2.5 font-mono font-semibold">{log.sequence_no}</td>
                        <td className="py-2 px-2.5 font-mono text-blue-800">{log.event_type}</td>
                        <td className="py-2 px-2.5">
                          <div>{log.actor_email ?? 'system'}</div>
                          <div className="text-[11px] text-slate-500">{log.actor_role}</div>
                        </td>
                        <td className="py-2 px-2.5">{log.module}</td>
                        <td className="py-2 px-2.5 font-mono text-[11px] text-slate-600">
                          {log.record_hash.slice(0, 16)}...
                        </td>
                        <td className="py-2 px-2.5 font-mono text-[11px] text-slate-500">
                          {log.created_at}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              <div className="flex justify-end gap-2 text-xs">
                <button
                  type="button"
                  disabled={auditPage <= 1}
                  onClick={() => setAuditPage((p) => p - 1)}
                  className="rounded border border-slate-200 px-2.5 py-1 disabled:opacity-40"
                >
                  Sebelumnya
                </button>
                <span className="font-mono py-1">
                  Hal {auditPage} / {auditLastPage}
                </span>
                <button
                  type="button"
                  disabled={auditPage >= auditLastPage}
                  onClick={() => setAuditPage((p) => p + 1)}
                  className="rounded border border-slate-200 px-2.5 py-1 disabled:opacity-40"
                >
                  Berikutnya
                </button>
              </div>
            </>
          )}
        </div>
      )}

      {/* BACKUPS TAB */}
      {tab === 'backups' && (
        <div className="bg-white border border-slate-200 rounded-xl p-5 space-y-4">
          {apiUser.permissions.backup === 'none' ? (
            <div className="flex items-center gap-3 text-sm text-rose-700 py-6 justify-center">
              <Lock className="h-5 w-5" />
              <span>Akses Backup &amp; Pemulihan Bencana dibatasi hanya untuk Super Admin &amp; Owner.</span>
            </div>
          ) : (
            <>
              <div className="flex flex-wrap items-center justify-between gap-3">
                <p className="text-xs text-slate-600">
                  Snapshot database PostgreSQL (`pg_dump`) terverifikasi SHA-256. Lihat juga `DISASTER_RECOVERY.md`.
                </p>
                {apiUser.permissions.backup === 'full' && (
                  <button
                    type="button"
                    onClick={handleCreateBackup}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-3.5 py-2 text-xs font-semibold text-white hover:bg-blue-800"
                  >
                    <DatabaseBackup className="h-4 w-4" />
                    <span>Buat Snapshot Backup Sekarang</span>
                  </button>
                )}
              </div>

              <div className="overflow-x-auto">
                <table className="w-full text-left text-xs border-collapse">
                  <thead>
                    <tr className="border-b border-slate-200 text-slate-500">
                      <th className="py-2.5 px-3">Nama File Backup</th>
                      <th className="py-2.5 px-3 text-right">Ukuran</th>
                      <th className="py-2.5 px-3">Checksum SHA-256</th>
                      <th className="py-2.5 px-3">Dibuat</th>
                      <th className="py-2.5 px-3 text-right">Aksi</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {backups.map((b) => (
                      <tr key={b.filename} className="hover:bg-slate-50">
                        <td className="py-2.5 px-3 font-mono font-semibold text-slate-800">
                          {b.filename}
                        </td>
                        <td className="py-2.5 px-3 text-right font-mono">
                          {(b.size_bytes / 1024).toFixed(1)} KB
                        </td>
                        <td className="py-2.5 px-3 font-mono text-[11px] text-slate-600">
                          {b.sha256 ? `${b.sha256.slice(0, 20)}...` : '-'}
                        </td>
                        <td className="py-2.5 px-3 text-slate-500">{b.created_at}</td>
                        <td className="py-2.5 px-3 text-right space-x-2">
                          <button
                            type="button"
                            onClick={() => handleVerifyBackup(b.filename)}
                            className="inline-flex items-center gap-1 rounded border border-slate-200 px-2 py-1 text-[11px] font-medium text-slate-700 hover:bg-slate-50"
                          >
                            <FileCheck2 className="h-3 w-3" /> Verifikasi
                          </button>
                          {apiUser.permissions.backup === 'full' && (
                            <button
                              type="button"
                              onClick={async () => {
                                setError(null);
                                try {
                                  await api.downloadBackup(b.filename);
                                } catch (err) {
                                  setError(err instanceof Error ? err.message : 'Gagal mengunduh backup.');
                                }
                              }}
                              className="inline-flex items-center gap-1 rounded border border-blue-200 bg-blue-50 px-2 py-1 text-[11px] font-medium text-blue-700 hover:bg-blue-100"
                            >
                              <HardDriveDownload className="h-3 w-3" /> Unduh
                            </button>
                          )}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </>
          )}
        </div>
      )}
      {/* PAYMENTS TAB */}
      {tab === 'payments' && (
        <div className="space-y-5">
          {paymentSummary && (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
              <div className="bg-white border border-slate-200 rounded-xl p-4">
                <p className="text-xs text-slate-500">Piutang Belum Lunas (AR)</p>
                <p className="font-mono text-lg font-semibold text-blue-700 mt-1">
                  Rp {paymentSummary.total_receivable_outstanding.toLocaleString('id-ID')}
                </p>
              </div>
              <div className="bg-white border border-slate-200 rounded-xl p-4">
                <p className="text-xs text-slate-500">Hutang Supplier (AP)</p>
                <p className="font-mono text-lg font-semibold text-amber-700 mt-1">
                  Rp {paymentSummary.total_payable_outstanding.toLocaleString('id-ID')}
                </p>
              </div>
              <div className="bg-white border border-slate-200 rounded-xl p-4">
                <p className="text-xs text-slate-500">Jatuh Tempo (Overdue)</p>
                <p className="font-mono text-lg font-semibold text-rose-700 mt-1">
                  Rp {paymentSummary.total_overdue.toLocaleString('id-ID')}
                </p>
              </div>
              <div className="bg-white border border-slate-200 rounded-xl p-4">
                <p className="text-xs text-slate-500">Total Sudah Dibayar</p>
                <p className="font-mono text-lg font-semibold text-emerald-700 mt-1">
                  Rp {paymentSummary.total_settled.toLocaleString('id-ID')}
                </p>
              </div>
            </div>
          )}

          {payingInvoice && (
            <form
              onSubmit={async (e) => {
                e.preventDefault();
                setError(null);
                setNotice(null);
                try {
                  const updated = await api.markPaymentPaid(
                    payingInvoice.id,
                    payMethod,
                    Number(payAmount)
                  );
                  setNotice(
                    `Pembayaran ${updated.invoice_no} berhasil (${updated.status === 'paid' ? 'Lunas' : 'Cicilan / Partial'}).`
                  );
                  setPayingInvoice(null);
                  loadData();
                } catch (err) {
                  setError(err instanceof Error ? err.message : 'Gagal memproses pembayaran.');
                }
              }}
              className="bg-blue-50/70 border border-blue-200 rounded-xl p-4 flex flex-wrap items-end gap-3"
            >
              <div className="min-w-[180px]">
                <p className="text-[11px] font-semibold text-blue-800">
                  Proses Pembayaran: {payingInvoice.invoice_no}
                </p>
                <p className="text-xs text-slate-600">{payingInvoice.party_name}</p>
              </div>
              <div>
                <label className="block text-[11px] text-slate-600 mb-1">Nominal Bayar (Rp)</label>
                <input
                  required
                  type="number"
                  min={1}
                  max={Number(payingInvoice.total_amount) - Number(payingInvoice.paid_amount)}
                  value={payAmount}
                  onChange={(e) => setPayAmount(e.target.value)}
                  className="h-8 w-44 rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-mono"
                />
              </div>
              <div>
                <label className="block text-[11px] text-slate-600 mb-1">Metode Pembayaran</label>
                <select
                  value={payMethod}
                  onChange={(e) => setPayMethod(e.target.value)}
                  className="h-8 rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
                >
                  <option value="Transfer BCA">Transfer BCA</option>
                  <option value="Virtual Account Mandiri">Virtual Account Mandiri</option>
                  <option value="RTGS Bank Mandiri">RTGS Bank Mandiri</option>
                  <option value="Transfer BNI">Transfer BNI</option>
                  <option value="Tunai Kasir">Tunai Kasir</option>
                </select>
              </div>
              <button
                type="submit"
                className="h-8 rounded-lg bg-emerald-600 px-3.5 text-xs font-semibold text-white hover:bg-emerald-700"
              >
                Simpan Pembayaran
              </button>
              <button
                type="button"
                onClick={() => setPayingInvoice(null)}
                className="h-8 rounded-lg border border-slate-300 bg-white px-3 text-xs text-slate-600 hover:bg-slate-50"
              >
                Batal
              </button>
            </form>
          )}

          <div className="bg-white border border-slate-200 rounded-xl p-5 space-y-4">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <h2 className="text-sm font-semibold text-slate-900">Daftar Faktur Piutang &amp; Hutang</h2>
              <div className="flex items-center gap-2">
                <select
                  value={paymentDirection}
                  onChange={(e) => setPaymentDirection(e.target.value)}
                  className="h-8 rounded-lg border border-slate-200 px-2.5 text-xs"
                >
                  <option value="all">Semua (AR &amp; AP)</option>
                  <option value="receivable">Piutang Pelanggan (AR)</option>
                  <option value="payable">Hutang Supplier (AP)</option>
                </select>
                <button
                  type="button"
                  onClick={() => {
                    const header = 'No Faktur,Tipe,Mitra,Jatuh Tempo,Total (Rp),Terbayar (Rp),Status,Metode\n';
                    const rows = payments
                      .map(
                        (p) =>
                          `"${p.invoice_no}","${p.direction}","${p.party_name}","${p.due_date}",${p.total_amount},${p.paid_amount},"${p.status}","${p.payment_method ?? ''}"`
                      )
                      .join('\n');
                    const blob = new Blob([header + rows], { type: 'text/csv;charset=utf-8;' });
                    const url = URL.createObjectURL(blob);
                    const a = document.createElement('a');
                    a.href = url;
                    a.download = `stockflow-tagihan-${paymentDirection}-${new Date().toISOString().slice(0, 10)}.csv`;
                    a.click();
                    URL.revokeObjectURL(url);
                  }}
                  className="inline-flex h-8 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 text-xs font-medium text-slate-700 hover:bg-slate-50"
                >
                  <HardDriveDownload className="h-3.5 w-3.5" />
                  <span>Ekspor CSV</span>
                </button>
                <button
                  type="button"
                  onClick={() => window.print()}
                  className="inline-flex h-8 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 text-xs font-medium text-slate-700 hover:bg-slate-50"
                >
                  <span>Cetak Dokumen</span>
                </button>
              </div>
            </div>

            {(apiUser.role === 'finance' || apiUser.role === 'owner' || apiUser.role === 'super_admin') && (
              <div className="rounded-lg border border-slate-200 bg-slate-50 p-3 flex flex-wrap items-center justify-between gap-2 text-xs">
                <div className="flex items-center gap-2">
                  <Lock className="h-3.5 w-3.5 text-slate-600" />
                  <span className="font-semibold text-slate-800">Penutupan Periode Akuntansi:</span>
                  <input
                    type="month"
                    value={periodYm}
                    onChange={(e) => setPeriodYm(e.target.value)}
                    className="h-7 rounded border border-slate-200 bg-white px-2 text-xs"
                  />
                  <button
                    type="button"
                    onClick={async () => {
                      try {
                        const res = await api.closePeriod(periodYm);
                        setNotice(res.message);
                        const p = await api.getPeriods();
                        setPeriods(p.periods);
                      } catch (err) {
                        setError(err instanceof Error ? err.message : 'Gagal menutup periode');
                      }
                    }}
                    className="rounded bg-slate-900 px-2.5 py-1 text-[11px] font-semibold text-white hover:bg-slate-800"
                  >
                    Tutup Periode
                  </button>
                  <button
                    type="button"
                    onClick={async () => {
                      const p = await api.getPeriods().catch(() => ({ periods: [] }));
                      setPeriods(p.periods);
                    }}
                    className="rounded border border-slate-200 bg-white px-2.5 py-1 text-[11px] text-slate-700 hover:bg-slate-100"
                  >
                    Cek Status
                  </button>
                </div>
                {periods.length > 0 && (
                  <div className="flex flex-wrap gap-1.5">
                    {periods.map((pr) => (
                      <span
                        key={pr.id}
                        className={`inline-flex items-center gap-1 rounded-full px-2 py-0.5 text-[10px] font-semibold ${
                          pr.is_closed ? 'bg-rose-100 text-rose-800' : 'bg-emerald-100 text-emerald-800'
                        }`}
                      >
                        {pr.period_ym}: {pr.is_closed ? 'Terkunci' : 'Terbuka'}
                        {pr.is_closed && (
                          <button
                            type="button"
                            onClick={async () => {
                              await api.reopenPeriod(pr.period_ym);
                              const p = await api.getPeriods();
                              setPeriods(p.periods);
                            }}
                            className="underline ml-1"
                          >
                            Buka
                          </button>
                        )}
                      </span>
                    ))}
                  </div>
                )}
              </div>
            )}

            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs border-collapse">
                <thead>
                  <tr className="border-b border-slate-200 text-slate-500">
                    <th className="py-2.5 px-3">No. Faktur</th>
                    <th className="py-2.5 px-3">Tipe</th>
                    <th className="py-2.5 px-3">Mitra / Pelanggan</th>
                    <th className="py-2.5 px-3">Jatuh Tempo</th>
                    <th className="py-2.5 px-3 text-right">Total</th>
                    <th className="py-2.5 px-3 text-right">Terbayar</th>
                    <th className="py-2.5 px-3">Status</th>
                    <th className="py-2.5 px-3 text-right">Aksi</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {payments.map((inv) => (
                    <tr key={inv.id} className="hover:bg-slate-50">
                      <td className="py-2.5 px-3 font-mono font-semibold">{inv.invoice_no}</td>
                      <td className="py-2.5 px-3">
                        <span
                          className={`inline-flex rounded px-2 py-0.5 text-[11px] font-medium ${
                            inv.direction === 'receivable'
                              ? 'bg-blue-50 text-blue-700'
                              : 'bg-amber-50 text-amber-800'
                          }`}
                        >
                          {inv.direction === 'receivable' ? 'Piutang (AR)' : 'Hutang (AP)'}
                        </span>
                      </td>
                      <td className="py-2.5 px-3 font-medium text-slate-900">{inv.party_name}</td>
                      <td className="py-2.5 px-3 font-mono text-slate-600">{inv.due_date}</td>
                      <td className="py-2.5 px-3 text-right font-mono">
                        Rp {Number(inv.total_amount).toLocaleString('id-ID')}
                      </td>
                      <td className="py-2.5 px-3 text-right font-mono">
                        Rp {Number(inv.paid_amount).toLocaleString('id-ID')}
                      </td>
                      <td className="py-2.5 px-3">
                        <span
                          className={`inline-flex rounded-full px-2 py-0.5 text-[11px] font-medium ${
                            inv.status === 'paid'
                              ? 'bg-emerald-100 text-emerald-800'
                              : inv.status === 'overdue'
                              ? 'bg-rose-100 text-rose-800'
                              : inv.status === 'partial'
                              ? 'bg-amber-100 text-amber-800'
                              : 'bg-slate-100 text-slate-700'
                          }`}
                        >
                          {inv.status}
                        </span>
                      </td>
                      <td className="py-2.5 px-3 text-right">
                        {inv.status !== 'paid' && apiUser.permissions.pembayaran === 'full' ? (
                          <button
                            type="button"
                            onClick={() => {
                              const remaining =
                                Number(inv.total_amount) - Number(inv.paid_amount);
                              setPayingInvoice(inv);
                              setPayAmount(String(remaining));
                              setPayMethod(inv.payment_method ?? 'Transfer BCA');
                            }}
                            className="rounded bg-emerald-600 px-2.5 py-1 text-[11px] font-semibold text-white hover:bg-emerald-700"
                          >
                            Bayar / Lunasi
                          </button>
                        ) : (
                          <span className="text-slate-400">{inv.payment_method ?? 'Hanya Lihat'}</span>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      )}

      {/* REPORTS TAB */}
      {tab === 'reports' && report && (
        <div className="space-y-5">
          <div className="bg-white border border-slate-200 rounded-xl p-5 flex flex-wrap items-center justify-between gap-3">
            <div>
              <h2 className="text-sm font-semibold text-slate-900">Ringkasan Valuasi &amp; Kinerja Gudang</h2>
              <p className="text-xs text-slate-500 mt-0.5">
                Dihitung langsung dari PostgreSQL · Total Jejak Audit: {report.audit_total_records} catatan
              </p>
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <button
                type="button"
                onClick={() => window.print()}
                className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-2 text-xs font-medium text-slate-700 hover:bg-slate-50"
              >
                <span>Cetak Laporan</span>
              </button>
              <button
                type="button"
                onClick={async () => {
                  const list = await api.getReportFavorites().catch(() => ({ favorites: [] }));
                  setFavorites(list.favorites);
                }}
                className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-2 text-xs font-medium text-slate-700 hover:bg-slate-50"
              >
                <span>Muat Favorit</span>
              </button>
              <button
                type="button"
                onClick={() => {
                  const header = 'Gudang,Kota,SKU,Total Unit,Nilai Stok (Rp),Stok Menipis\n';
                  const rows = report.warehouses
                    .map((w) => `"${w.name}","${w.city}",${w.sku_count},${w.total_units},${w.stock_value},${w.low_stock_count}`)
                    .join('\n');
                  const blob = new Blob([header + rows], { type: 'text/csv;charset=utf-8;' });
                  const url = URL.createObjectURL(blob);
                  const a = document.createElement('a');
                  a.href = url;
                  a.download = `stockflow-executive-report-${new Date().toISOString().slice(0, 10)}.csv`;
                  a.click();
                  URL.revokeObjectURL(url);
                }}
                className="inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-3.5 py-2 text-xs font-semibold text-white hover:bg-blue-800"
              >
                <HardDriveDownload className="h-4 w-4" />
                <span>Ekspor CSV Eksekutif</span>
              </button>
            </div>
          </div>

          <div className="bg-white border border-slate-200 rounded-xl p-4 flex flex-wrap items-center justify-between gap-2">
            <form
              onSubmit={async (e) => {
                e.preventDefault();
                if (!favName.trim()) return;
                await api.saveReportFavorite(favName.trim(), { scope: 'executive', date: new Date().toISOString().slice(0, 10) });
                setFavName('');
                const list = await api.getReportFavorites();
                setFavorites(list.favorites);
                setNotice('Laporan favorit disimpan.');
              }}
              className="flex items-center gap-2"
            >
              <input
                type="text"
                value={favName}
                onChange={(e) => setFavName(e.target.value)}
                placeholder="Nama laporan favorit..."
                className="h-8 rounded-lg border border-slate-200 px-2.5 text-xs"
              />
              <button
                type="submit"
                className="rounded-lg bg-slate-900 px-3 h-8 text-xs font-semibold text-white hover:bg-slate-800"
              >
                Simpan Favorit
              </button>
            </form>
            {favorites.length > 0 && (
              <div className="flex flex-wrap gap-1.5">
                {favorites.map((f) => (
                  <span key={f.id} className="inline-flex items-center gap-1.5 rounded-full bg-blue-50 border border-blue-200 px-2.5 py-0.5 text-[11px] font-medium text-blue-800">
                    {f.name}
                    <button
                      type="button"
                      onClick={async () => {
                        await api.deleteReportFavorite(f.id);
                        setFavorites((prev) => prev.filter((x) => x.id !== f.id));
                      }}
                      className="text-rose-600 font-bold"
                    >
                      ×
                    </button>
                  </span>
                ))}
              </div>
            )}
          </div>

          <div className="bg-white border border-slate-200 rounded-xl p-5 overflow-x-auto">
            <h3 className="text-sm font-semibold text-slate-900 mb-3">Valuasi Persediaan per Hub Gudang</h3>
            <table className="w-full text-left text-xs border-collapse">
              <thead>
                <tr className="border-b border-slate-200 text-slate-500">
                  <th className="py-2 px-3">Gudang</th>
                  <th className="py-2 px-3">Kota</th>
                  <th className="py-2 px-3 text-right">Jumlah SKU</th>
                  <th className="py-2 px-3 text-right">Total Unit</th>
                  <th className="py-2 px-3 text-right">Stok Menipis</th>
                  <th className="py-2 px-3 text-right">Nilai Aset Stok</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {report.warehouses.map((w) => (
                  <tr key={w.id} className="hover:bg-slate-50">
                    <td className="py-2.5 px-3 font-medium text-slate-900">{w.name}</td>
                    <td className="py-2.5 px-3 text-slate-600">{w.city}</td>
                    <td className="py-2.5 px-3 text-right font-mono">{w.sku_count}</td>
                    <td className="py-2.5 px-3 text-right font-mono">{Number(w.total_units).toLocaleString('id-ID')}</td>
                    <td className="py-2.5 px-3 text-right font-mono text-rose-700">{w.low_stock_count}</td>
                    <td className="py-2.5 px-3 text-right font-mono font-semibold text-slate-900">
                      Rp {Number(w.stock_value).toLocaleString('id-ID')}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <div className="bg-white border border-slate-200 rounded-xl p-5 overflow-x-auto">
            <h3 className="text-sm font-semibold text-slate-900 mb-3">Valuasi per Kategori Produk</h3>
            <table className="w-full text-left text-xs border-collapse">
              <thead>
                <tr className="border-b border-slate-200 text-slate-500">
                  <th className="py-2 px-3">Kategori</th>
                  <th className="py-2 px-3 text-right">SKU</th>
                  <th className="py-2 px-3 text-right">Total Unit</th>
                  <th className="py-2 px-3 text-right">Nilai Stok</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {report.categories.map((c) => (
                  <tr key={c.category} className="hover:bg-slate-50">
                    <td className="py-2.5 px-3 font-medium text-slate-900">{c.category}</td>
                    <td className="py-2.5 px-3 text-right font-mono">{c.sku_count}</td>
                    <td className="py-2.5 px-3 text-right font-mono">{Number(c.total_units).toLocaleString('id-ID')}</td>
                    <td className="py-2.5 px-3 text-right font-mono font-semibold">
                      Rp {Number(c.stock_value).toLocaleString('id-ID')}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  );
};
