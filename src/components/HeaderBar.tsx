import React, { useEffect, useState } from 'react';
import { Bell, ChevronRight, Copy, Globe, History, KeyRound, LogOut, Menu, ShieldCheck, Trash2, X } from 'lucide-react';
import { MODULES } from '../data/mockData';
import { api, ApiLoginHistoryItem, ApiNotificationItem } from '../lib/api';
import { ModuleId, UserAccount } from '../types/stockflow';
import { EnterpriseTab } from './EnterpriseWorkspace';

interface HeaderBarProps {
  currentUser: UserAccount;
  permissions: Record<string, 'full' | 'view' | 'none'>;
  activeModule: ModuleId;
  activeEnterpriseTab: EnterpriseTab | null;
  onSelectEnterpriseTab: (tab: EnterpriseTab | null) => void;
  onOpenMobileMenu: () => void;
  onLogout: () => void;
}

export const HeaderBar: React.FC<HeaderBarProps> = ({
  currentUser,
  permissions,
  activeModule,
  activeEnterpriseTab,
  onSelectEnterpriseTab,
  onOpenMobileMenu,
  onLogout,
}) => {
  const currentModule = MODULES.find((m) => m.id === activeModule) ?? MODULES[0];
  const [lang, setLang] = useState<'id' | 'en'>(() => {
    try {
      return localStorage.getItem('stockflow_lang') === 'en' ? 'en' : 'id';
    } catch {
      return 'id';
    }
  });
  const [notifications, setNotifications] = useState<ApiNotificationItem[]>([]);
  const [notifOpen, setNotifOpen] = useState(false);
  const [notifUnread, setNotifUnread] = useState(true);
  const [notifPrefs, setNotifPrefs] = useState({ approvals: true, low_stock: true, overdue: true });
  const [historyOpen, setHistoryOpen] = useState(false);
  const [loginHistory, setLoginHistory] = useState<ApiLoginHistoryItem[]>([]);
  const [securityOpen, setSecurityOpen] = useState(false);
  const [secTab, setSecTab] = useState<'password' | 'tokens'>('password');
  const [curPass, setCurPass] = useState('');
  const [newPass, setNewPass] = useState('');
  const [secMsg, setSecMsg] = useState<string | null>(null);
  const [secErr, setSecErr] = useState<string | null>(null);
  const [secBusy, setSecBusy] = useState(false);
  const [tokens, setTokens] = useState<Array<{ id: number; name: string; last_used_at: string | null; expires_at: string | null; created_at: string }>>([]);
  const [tokenName, setTokenName] = useState('');
  const [createdPlainToken, setCreatedPlainToken] = useState<string | null>(null);
  const [twoFactorEnabled, setTwoFactorEnabled] = useState(false);
  const [trustedDevices, setTrustedDevices] = useState<Array<{ id: number; device_name: string; ip_address: string | null }>>([]);
  const [extIdentities, setExtIdentities] = useState<Array<{ id: number; provider: string; provider_email: string }>>([]);

  useEffect(() => {
    api
      .getNotifications()
      .then((res) => {
        setNotifications(res.notifications);
        setNotifUnread(res.unread ?? res.notifications.length > 0);
        if (res.preferences) setNotifPrefs(res.preferences);
      })
      .catch(() => {});
  }, [activeModule, activeEnterpriseTab]);

  const toggleLang = () => {
    const next = lang === 'id' ? 'en' : 'id';
    setLang(next);
    try {
      localStorage.setItem('stockflow_lang', next);
    } catch {
      // ignore
    }
  };

  const openHistory = async () => {
    setNotifOpen(false);
    setSecurityOpen(false);
    const next = !historyOpen;
    setHistoryOpen(next);
    if (next) {
      try {
        const res = await api.getLoginHistory();
        setLoginHistory(res.history);
      } catch {
        // ignore
      }
    }
  };

  const loadTokens = async () => {
    try {
      const res = await api.getTokens();
      setTokens(res.tokens);
    } catch {
      // ignore
    }
  };

  const openSecurity = async () => {
    setNotifOpen(false);
    setHistoryOpen(false);
    setSecMsg(null);
    setSecErr(null);
    const next = !securityOpen;
    setSecurityOpen(next);
    if (next) {
      await loadTokens();
      try {
        const [meRes, devRes, extRes] = await Promise.all([
          api.me(),
          api.getTrustedDevices().catch(() => ({ devices: [] })),
          api.getExternalIdentities().catch(() => ({ identities: [] })),
        ]);
        setTwoFactorEnabled(Boolean(meRes.user.two_factor_enabled));
        setTrustedDevices(devRes.devices);
        setExtIdentities(extRes.identities);
      } catch {
        // ignore
      }
    }
  };

  const handleToggleTwoFactor = async () => {
    setSecMsg(null);
    setSecErr(null);
    setSecBusy(true);
    try {
      const res = await api.toggleTwoFactor(!twoFactorEnabled);
      setTwoFactorEnabled(res.two_factor_enabled);
      setSecMsg(res.message);
    } catch (err) {
      setSecErr(err instanceof Error ? err.message : 'Gagal mengubah pengaturan 2FA');
    } finally {
      setSecBusy(false);
    }
  };

  const handleLogoutAll = async () => {
    setSecMsg(null);
    setSecErr(null);
    setSecBusy(true);
    try {
      await api.logoutAll();
      setSecurityOpen(false);
      onLogout();
    } catch (err) {
      setSecErr(err instanceof Error ? err.message : 'Gagal keluar dari semua perangkat');
    } finally {
      setSecBusy(false);
    }
  };

  const handleChangePassword = async (e: React.FormEvent) => {
    e.preventDefault();
    setSecMsg(null);
    setSecErr(null);
    setSecBusy(true);
    try {
      const res = await api.changePassword(curPass, newPass);
      setSecMsg(res.message);
      setCurPass('');
      setNewPass('');
    } catch (err) {
      setSecErr(err instanceof Error ? err.message : 'Gagal mengganti password');
    } finally {
      setSecBusy(false);
    }
  };

  const handleCreateToken = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!tokenName.trim()) return;
    setSecMsg(null);
    setSecErr(null);
    setSecBusy(true);
    try {
      const res = await api.createApiToken(tokenName.trim());
      setCreatedPlainToken(res.plain_text_token);
      setTokenName('');
      await loadTokens();
    } catch (err) {
      setSecErr(err instanceof Error ? err.message : 'Gagal membuat API key');
    } finally {
      setSecBusy(false);
    }
  };

  const handleRevokeToken = async (id: number) => {
    setSecMsg(null);
    setSecErr(null);
    try {
      const res = await api.revokeApiToken(id);
      setSecMsg(res.message);
      await loadTokens();
    } catch (err) {
      setSecErr(err instanceof Error ? err.message : 'Gagal mencabut API key');
    }
  };

  const allTabs: Array<{ id: EnterpriseTab; label: string; allowed: boolean }> = [
    { id: 'users', label: lang === 'en' ? 'Users' : 'Kelola Pengguna', allowed: permissions.users === 'full' },
    { id: 'audit', label: 'Audit Trail', allowed: permissions.audit !== 'none' },
    { id: 'backups', label: 'Backup & DR', allowed: permissions.backup !== 'none' },
  ];
  const tabs = allTabs.filter((t) => t.allowed);

  const tabTitles: Record<EnterpriseTab, string> = {
    products: lang === 'en' ? 'Products & Archive' : 'Produk & Arsip',
    suppliers: lang === 'en' ? 'Suppliers' : 'Data Supplier',
    customers: lang === 'en' ? 'Customers' : 'Data Pelanggan',
    movements: lang === 'en' ? 'Inbound & Outbound' : 'Penerimaan & Pengiriman',
    opname: 'Stock Opname',
    approvals: lang === 'en' ? 'Business Approvals' : 'Persetujuan Bisnis',
    payments: lang === 'en' ? 'Payments' : 'Pembayaran',
    reports: lang === 'en' ? 'Executive Reports' : 'Laporan Eksekutif',
    users: lang === 'en' ? 'User & Security Management' : 'Kelola Pengguna & Keamanan',
    audit: 'Audit Trail',
    backups: 'Backup & DR',
  };

  return (
    <header className="sticky top-0 z-20 min-h-16 bg-white border-b border-slate-200 px-4 sm:px-6 lg:px-8 py-2 flex flex-wrap items-center justify-between gap-3">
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
            {activeEnterpriseTab ? tabTitles[activeEnterpriseTab] : currentModule.label}
          </span>
        </nav>
      </div>

      {/* Right: Enterprise Governance Tabs + Notifications + Login History + Language + Role + Sign Out */}
      <div className="relative flex flex-wrap items-center gap-2 shrink-0">
        {tabs.length > 0 && (
          <div className="hidden md:flex items-center gap-1 rounded-lg bg-slate-100 p-1">
            {tabs.map((t) => (
              <button
                key={t.id}
                type="button"
                onClick={() => onSelectEnterpriseTab(activeEnterpriseTab === t.id ? null : t.id)}
                className={`rounded-md px-2.5 py-1 text-xs font-medium transition-colors ${
                  activeEnterpriseTab === t.id
                    ? 'bg-white text-blue-700 shadow-xs font-semibold'
                    : 'text-slate-600 hover:text-slate-900'
                }`}
              >
                {t.label}
              </button>
            ))}
          </div>
        )}

        {/* Notifications Bell */}
        <button
          type="button"
          onClick={() => {
            setHistoryOpen(false);
            setSecurityOpen(false);
            setNotifOpen((v) => !v);
          }}
          aria-label="Notifikasi"
          className="relative inline-flex h-9 w-9 items-center justify-center rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50"
        >
          <Bell className="h-4 w-4" />
          {notifications.length > 0 && notifUnread && (
            <span className="absolute -top-1 -right-1 flex h-4 min-w-4 items-center justify-center rounded-full bg-rose-600 px-1 text-[10px] font-bold text-white">
              {notifications.length}
            </span>
          )}
        </button>

        {/* Login History */}
        <button
          type="button"
          onClick={openHistory}
          title={lang === 'en' ? 'My Login History' : 'Riwayat Login Saya'}
          aria-label="Riwayat Login Saya"
          className="inline-flex h-9 w-9 items-center justify-center rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50"
        >
          <History className="h-4 w-4" />
        </button>

        {/* Account Security (Change Password & API Keys) */}
        <button
          type="button"
          onClick={openSecurity}
          title={lang === 'en' ? 'Account Security & API Keys' : 'Keamanan Akun & API Key'}
          aria-label="Keamanan Akun"
          className="inline-flex h-9 w-9 items-center justify-center rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50"
        >
          <KeyRound className="h-4 w-4" />
        </button>

        {/* Language Toggle (ID / EN) */}
        <button
          type="button"
          onClick={toggleLang}
          title="Ganti Bahasa (ID / EN)"
          className="inline-flex h-9 items-center gap-1 rounded-lg border border-slate-200 bg-white px-2.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
        >
          <Globe className="h-3.5 w-3.5 text-slate-500" />
          <span>{lang.toUpperCase()}</span>
        </button>

        <div className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-emerald-200 bg-emerald-50 px-3 text-xs font-medium text-emerald-800">
          <ShieldCheck className="h-3.5 w-3.5 text-emerald-700" aria-hidden="true" />
          <span>{currentUser.roleLabel}</span>
        </div>

        <button
          type="button"
          onClick={onLogout}
          className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 text-xs sm:text-sm font-medium text-slate-700 hover:bg-slate-50 hover:text-slate-900 transition-colors whitespace-nowrap shrink-0 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-600"
        >
          <LogOut className="h-3.5 w-3.5" aria-hidden="true" />
          <span className="hidden sm:inline">{lang === 'en' ? 'Sign Out' : 'Keluar'}</span>
        </button>

        {/* Notifications Dropdown */}
        {notifOpen && (
          <div className="absolute right-0 top-11 z-40 w-80 rounded-xl border border-slate-200 bg-white p-3 shadow-lg space-y-2">
            <div className="flex items-center justify-between">
              <p className="text-xs font-semibold text-slate-900">
                {lang === 'en' ? 'Operational Notifications' : 'Notifikasi Operasional'}
              </p>
              {notifications.length > 0 && (
                <button
                  type="button"
                  onClick={async () => {
                    await api.markNotificationsRead().catch(() => {});
                    setNotifUnread(false);
                  }}
                  className="text-[10px] font-medium text-blue-700 hover:underline"
                >
                  Tandai dibaca
                </button>
              )}
            </div>
            {notifications.length === 0 ? (
              <p className="text-xs text-slate-500 py-2">
                {lang === 'en' ? 'No active alerts.' : 'Tidak ada peringatan aktif.'}
              </p>
            ) : (
              notifications.map((n) => (
                <button
                  key={n.id}
                  type="button"
                  onClick={() => {
                    setNotifOpen(false);
                    onSelectEnterpriseTab(n.tab as EnterpriseTab);
                  }}
                  className="w-full text-left rounded-lg border border-slate-100 bg-slate-50 p-2.5 hover:bg-blue-50 transition-colors"
                >
                  <p className="text-xs font-semibold text-slate-900">{n.title}</p>
                  <p className="text-[11px] text-slate-600 mt-0.5">{n.detail}</p>
                </button>
              ))
            )}
            <div className="border-t border-slate-100 pt-2 space-y-1">
              <p className="text-[10px] font-semibold text-slate-500">Preferensi Notifikasi</p>
              <div className="flex flex-wrap gap-2 text-[10px] text-slate-700">
                {(
                  [
                    ['approvals', 'Persetujuan'],
                    ['low_stock', 'Stok Menipis'],
                    ['overdue', 'Faktur Tempo'],
                  ] as const
                ).map(([k, lbl]) => (
                  <label key={k} className="inline-flex items-center gap-1 cursor-pointer">
                    <input
                      type="checkbox"
                      checked={notifPrefs[k]}
                      onChange={async (e) => {
                        const next = { ...notifPrefs, [k]: e.target.checked };
                        setNotifPrefs(next);
                        await api.updateNotificationPreferences(next).catch(() => {});
                        const refreshed = await api.getNotifications().catch(() => null);
                        if (refreshed) setNotifications(refreshed.notifications);
                      }}
                    />
                    <span>{lbl}</span>
                  </label>
                ))}
              </div>
            </div>
          </div>
        )}

        {/* Login History Dropdown */}
        {historyOpen && (
          <div className="absolute right-0 top-11 z-40 w-96 rounded-xl border border-slate-200 bg-white p-3 shadow-lg space-y-2 max-h-80 overflow-y-auto">
            <p className="text-xs font-semibold text-slate-900">
              {lang === 'en' ? 'My Login History' : 'Riwayat Login Saya (Audit Log)'}
            </p>
            {loginHistory.length === 0 ? (
              <p className="text-xs text-slate-500 py-2">Belum ada catatan.</p>
            ) : (
              loginHistory.map((h) => (
                <div key={h.sequence_no} className="rounded-lg border border-slate-100 bg-slate-50 px-2.5 py-1.5 text-[11px]">
                  <div className="flex justify-between font-mono">
                    <span className="font-semibold text-blue-800">{h.event_type}</span>
                    <span className="text-slate-500">{h.ip_address ?? '-'}</span>
                  </div>
                  <p className="text-slate-500 font-mono mt-0.5">{h.created_at}</p>
                </div>
              ))
            )}
          </div>
        )}

        {/* Account Security Dropdown (Change Password & Personal API Keys) */}
        {securityOpen && (
          <div className="absolute right-0 top-11 z-40 w-96 rounded-xl border border-slate-200 bg-white p-3.5 shadow-lg space-y-3">
            <div className="flex items-center justify-between">
              <p className="text-xs font-semibold text-slate-900">
                {lang === 'en' ? 'Account Security' : 'Keamanan Akun'}
              </p>
              <button
                type="button"
                onClick={() => setSecurityOpen(false)}
                className="text-slate-400 hover:text-slate-600"
                aria-label="Tutup"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <div className="flex gap-1 rounded-lg bg-slate-100 p-1 text-xs">
              <button
                type="button"
                onClick={() => {
                  setSecTab('password');
                  setSecMsg(null);
                  setSecErr(null);
                }}
                className={`flex-1 rounded-md py-1 font-medium ${
                  secTab === 'password' ? 'bg-white text-blue-700 shadow-xs' : 'text-slate-600'
                }`}
              >
                {lang === 'en' ? 'Change Password' : 'Ganti Password'}
              </button>
              <button
                type="button"
                onClick={() => {
                  setSecTab('tokens');
                  setSecMsg(null);
                  setSecErr(null);
                }}
                className={`flex-1 rounded-md py-1 font-medium ${
                  secTab === 'tokens' ? 'bg-white text-blue-700 shadow-xs' : 'text-slate-600'
                }`}
              >
                API Key Pribadi
              </button>
            </div>

            {secMsg && (
              <p className="rounded-lg border border-emerald-200 bg-emerald-50 px-2.5 py-1.5 text-[11px] text-emerald-800">
                {secMsg}
              </p>
            )}
            {secErr && (
              <p className="rounded-lg border border-rose-200 bg-rose-50 px-2.5 py-1.5 text-[11px] text-rose-700">
                {secErr}
              </p>
            )}

            {secTab === 'password' ? (
              <div className="space-y-3">
                <form onSubmit={handleChangePassword} className="space-y-2">
                  <input
                    type="password"
                    required
                    value={curPass}
                    onChange={(e) => setCurPass(e.target.value)}
                    placeholder="Password lama"
                    className="w-full rounded-lg border border-slate-200 px-2.5 py-1.5 text-xs focus:border-blue-500 focus:outline-none"
                  />
                  <input
                    type="password"
                    required
                    value={newPass}
                    onChange={(e) => setNewPass(e.target.value)}
                    placeholder="Password baru (min 8 kar, huruf besar/kecil, angka)"
                    className="w-full rounded-lg border border-slate-200 px-2.5 py-1.5 text-xs focus:border-blue-500 focus:outline-none"
                  />
                  <button
                    type="submit"
                    disabled={secBusy}
                    className="w-full rounded-lg bg-blue-600 py-1.5 text-xs font-semibold text-white hover:bg-blue-700 disabled:opacity-50"
                  >
                    {secBusy ? 'Menyimpan...' : 'Perbarui Password'}
                  </button>
                </form>

                <div className="border-t border-slate-100 pt-2.5 flex items-center justify-between gap-2">
                  <div className="min-w-0">
                    <p className="text-[11px] font-semibold text-slate-800">Verifikasi 2 Langkah (2FA OTP)</p>
                    <p className="text-[10px] text-slate-500">
                      Status: {twoFactorEnabled ? 'Aktif (wajib OTP saat login)' : 'Nonaktif'}
                    </p>
                  </div>
                  <button
                    type="button"
                    disabled={secBusy}
                    onClick={handleToggleTwoFactor}
                    className={`shrink-0 rounded-lg px-2.5 py-1 text-[11px] font-semibold ${
                      twoFactorEnabled
                        ? 'bg-emerald-100 text-emerald-800 hover:bg-emerald-200'
                        : 'bg-slate-200 text-slate-700 hover:bg-slate-300'
                    }`}
                  >
                    {twoFactorEnabled ? 'Nonaktifkan' : 'Aktifkan'}
                  </button>
                </div>

                <div className="border-t border-slate-100 pt-2 space-y-1.5">
                  <div className="flex items-center justify-between text-[10px] text-slate-600">
                    <span>Perangkat Tepercaya: <strong>{trustedDevices.length}</strong> · Tautan SSO: <strong>{extIdentities.length}</strong></span>
                    <button
                      type="button"
                      onClick={async () => {
                        await api.registerTrustedDevice(navigator.userAgent.slice(0, 40) || 'Browser Utama').catch(() => {});
                        const d = await api.getTrustedDevices().catch(() => ({ devices: [] }));
                        setTrustedDevices(d.devices);
                      }}
                      className="text-blue-700 hover:underline font-medium"
                    >
                      + Tandai Perangkat Ini
                    </button>
                  </div>
                  <button
                    type="button"
                    disabled={secBusy}
                    onClick={async () => {
                      try {
                        const data = await api.exportMyData();
                        const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' });
                        const url = URL.createObjectURL(blob);
                        const a = document.createElement('a');
                        a.href = url;
                        a.download = `stockflow-data-pribadi-${currentUser.id}.json`;
                        a.click();
                        URL.revokeObjectURL(url);
                      } catch {
                        // ignore
                      }
                    }}
                    className="w-full rounded-lg border border-slate-200 bg-slate-50 py-1.5 text-[11px] font-semibold text-slate-700 hover:bg-slate-100"
                  >
                    Unduh Data Pribadi Saya (JSON)
                  </button>
                  <button
                    type="button"
                    disabled={secBusy}
                    onClick={handleLogoutAll}
                    className="w-full rounded-lg border border-rose-200 bg-rose-50 py-1.5 text-[11px] font-semibold text-rose-700 hover:bg-rose-100 disabled:opacity-50"
                  >
                    Keluar dari Semua Perangkat (Cabut Semua Sesi)
                  </button>
                </div>
              </div>
            ) : (
              <div className="space-y-2.5">
                <form onSubmit={handleCreateToken} className="flex gap-1.5">
                  <input
                    type="text"
                    required
                    value={tokenName}
                    onChange={(e) => setTokenName(e.target.value)}
                    placeholder="Nama API Key (mis. Integrasi ERP)"
                    className="flex-1 rounded-lg border border-slate-200 px-2.5 py-1.5 text-xs focus:border-blue-500 focus:outline-none"
                  />
                  <button
                    type="submit"
                    disabled={secBusy}
                    className="rounded-lg bg-blue-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-blue-700 disabled:opacity-50"
                  >
                    Buat
                  </button>
                </form>

                {createdPlainToken && (
                  <div className="rounded-lg border border-amber-200 bg-amber-50 p-2 text-[11px] space-y-1">
                    <p className="font-semibold text-amber-900">Salin token ini sekarang (hanya tampil sekali):</p>
                    <div className="flex items-center gap-1 font-mono bg-white border border-amber-200 rounded px-2 py-1">
                      <span className="truncate flex-1">{createdPlainToken}</span>
                      <button
                        type="button"
                        onClick={() => navigator.clipboard?.writeText(createdPlainToken)}
                        className="text-amber-700 hover:text-amber-900"
                        title="Salin Token"
                      >
                        <Copy className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </div>
                )}

                <div className="max-h-40 overflow-y-auto space-y-1.5">
                  {tokens.length === 0 ? (
                    <p className="text-[11px] text-slate-500">Belum ada API key aktif.</p>
                  ) : (
                    tokens.map((t) => (
                      <div key={t.id} className="flex items-center justify-between rounded-lg border border-slate-100 bg-slate-50 px-2.5 py-1.5 text-[11px]">
                        <div className="min-w-0">
                          <p className="font-semibold text-slate-800 truncate">{t.name}</p>
                          <p className="text-[10px] text-slate-500 font-mono">
                            Dibuat: {t.created_at.slice(0, 10)}
                          </p>
                        </div>
                        <button
                          type="button"
                          onClick={() => handleRevokeToken(t.id)}
                          className="text-rose-600 hover:text-rose-800 p-1"
                          title="Cabut Token"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </div>
                    ))
                  )}
                </div>
              </div>
            )}
          </div>
        )}
      </div>
    </header>
  );
};
