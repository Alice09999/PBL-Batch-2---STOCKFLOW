import React, { useState } from 'react';
import {
  AlertCircle,
  ArrowRight,
  Boxes,
  Check,
  Eye,
  EyeOff,
  Lock,
  Mail,
  ShieldCheck,
} from 'lucide-react';
import { USER_ACCOUNTS } from '../data/mockData';
import { UserAccount } from '../types/stockflow';

interface LoginPageProps {
  onLoginSuccess: (user: UserAccount, rememberMe: boolean) => void;
}

const WAREHOUSE_HERO_IMAGE = '/src/assets/images/stockflow_warehouse_hero_1795700037219.jpg';

export const LoginPage: React.FC<LoginPageProps> = ({ onLoginSuccess }) => {
  const [email, setEmail] = useState(USER_ACCOUNTS[0].email);
  const [password, setPassword] = useState(USER_ACCOUNTS[0].password);
  const [showPassword, setShowPassword] = useState(false);
  const [rememberMe, setRememberMe] = useState(true);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);
  const [selectedDemoId, setSelectedDemoId] = useState<string>(USER_ACCOUNTS[0].id);
  const [imageError, setImageError] = useState(false);

  const selectedAccount = USER_ACCOUNTS.find((acc) => acc.id === selectedDemoId) ?? USER_ACCOUNTS[0];

  const handleSubmit = (event: React.FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setErrorMessage(null);

    const normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail || !password) {
      setErrorMessage('Masukkan alamat email dan kata sandi akun Anda untuk melanjutkan.');
      return;
    }

    const matchedUser = USER_ACCOUNTS.find(
      (acc) => acc.email.toLowerCase() === normalizedEmail && acc.password === password
    );

    if (!matchedUser) {
      setErrorMessage(
        'Email atau kata sandi tidak cocok. Periksa kembali kredensial atau pilih salah satu akun peran di bawah.'
      );
      return;
    }

    onLoginSuccess(matchedUser, rememberMe);
  };

  const handleSelectRole = (account: UserAccount) => {
    setSelectedDemoId(account.id);
    setEmail(account.email);
    setPassword(account.password);
    setErrorMessage(null);
  };

  const handleQuickLogin = (account: UserAccount) => {
    setSelectedDemoId(account.id);
    setEmail(account.email);
    setPassword(account.password);
    setErrorMessage(null);
    onLoginSuccess(account, rememberMe);
  };

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col lg:grid lg:grid-cols-12">
      {/* Left Architectural Logistics Showcase */}
      <aside className="relative lg:col-span-5 bg-slate-900 text-white flex flex-col justify-between overflow-hidden min-h-[280px] lg:min-h-screen">
        {!imageError ? (
          <img
            src={WAREHOUSE_HERO_IMAGE}
            alt="Interior gudang distribusi StockFlow dengan rak palet tertata rapi"
            referrerPolicy="no-referrer"
            onError={() => setImageError(true)}
            className="absolute inset-0 h-full w-full object-cover opacity-55"
          />
        ) : (
          <div
            aria-hidden="true"
            className="absolute inset-0 bg-gradient-to-br from-slate-900 via-slate-800 to-blue-950"
          />
        )}

        <div
          aria-hidden="true"
          className="absolute inset-0 bg-gradient-to-t from-slate-950 via-slate-950/65 to-slate-950/45"
        />

        {/* Brand Wordmark */}
        <div className="relative z-10 p-8 lg:p-10">
          <div className="inline-flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-blue-600 text-white shadow-sm">
              <Boxes className="h-5 w-5" aria-hidden="true" />
            </div>
            <div>
              <span className="font-display text-xl font-bold tracking-tight text-white whitespace-nowrap">
                StockFlow
              </span>
              <p className="text-xs text-slate-300">Distribusi &amp; Manajemen Persediaan</p>
            </div>
          </div>
        </div>

        {/* Value Statement */}
        <div className="relative z-10 p-8 lg:p-10 space-y-6">
          <div className="space-y-3 max-w-md">
            <p className="text-xs font-medium text-blue-300 tracking-wide">
              PT Nusantara Niaga Distribusi
            </p>
            <h1 className="font-display text-2xl sm:text-3xl font-semibold leading-tight tracking-tight text-white text-balance">
              Kendali penuh atas distribusi, stok gudang, dan keputusan bisnis.
            </h1>
            <p className="text-sm leading-relaxed text-slate-300">
              Platform terpusat untuk memantau pergerakan barang grosir, pengadaan supplier,
              penerimaan gudang, hingga pelaporan keuangan antar cabang.
            </p>
          </div>

          <div className="border-t border-white/15 pt-5 grid grid-cols-3 gap-4 max-w-md">
            <div>
              <p className="font-mono text-lg font-semibold text-white tabular-nums">4 Gudang</p>
              <p className="text-xs text-slate-300 mt-0.5">Hub Regional</p>
            </div>
            <div>
              <p className="font-mono text-lg font-semibold text-white tabular-nums">486 SKU</p>
              <p className="text-xs text-slate-300 mt-0.5">Produk Grosir</p>
            </div>
            <div>
              <p className="font-mono text-lg font-semibold text-white tabular-nums">6 Peran</p>
              <p className="text-xs text-slate-300 mt-0.5">Hak Akses RBAC</p>
            </div>
          </div>
        </div>
      </aside>

      {/* Right Authentication Workspace */}
      <main className="lg:col-span-7 flex items-center justify-center p-6 sm:p-10 lg:p-12 bg-slate-50">
        <div className="w-full max-w-xl bg-white border border-slate-200 rounded-xl p-6 sm:p-8 lg:p-10 space-y-7">
          {/* Header */}
          <div className="space-y-1.5">
            <h2 className="font-display text-2xl font-semibold tracking-tight text-slate-900">
              Masuk ke Akun Operasional
            </h2>
            <p className="text-sm text-slate-600">
              Gunakan kredensial perusahaan atau pilih akun peran di bawah untuk mengakses dashboard analitik.
            </p>
          </div>

          {/* Login Form */}
          <form onSubmit={handleSubmit} className="space-y-4" noValidate>
            {errorMessage && (
              <div
                role="alert"
                className="flex items-start gap-2.5 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-3 text-sm text-rose-800"
              >
                <AlertCircle className="h-4 w-4 shrink-0 mt-0.5 text-rose-600" aria-hidden="true" />
                <span>{errorMessage}</span>
              </div>
            )}

            <div className="space-y-1.5">
              <label htmlFor="login-email" className="block text-sm font-medium text-slate-700">
                Email Perusahaan
              </label>
              <div className="relative">
                <Mail
                  className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 h-4 w-4 text-slate-400"
                  aria-hidden="true"
                />
                <input
                  id="login-email"
                  type="email"
                  autoComplete="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="nama@stockflow.id"
                  className="w-full h-11 rounded-lg border border-slate-300 bg-white pl-10 pr-4 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/15 transition-colors"
                />
              </div>
            </div>

            <div className="space-y-1.5">
              <div className="flex items-center justify-between">
                <label htmlFor="login-password" className="block text-sm font-medium text-slate-700">
                  Kata Sandi
                </label>
                <span className="text-xs text-slate-500 font-mono">Demo: Password123</span>
              </div>
              <div className="relative">
                <Lock
                  className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 h-4 w-4 text-slate-400"
                  aria-hidden="true"
                />
                <input
                  id="login-password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Masukkan kata sandi"
                  className="w-full h-11 rounded-lg border border-slate-300 bg-white pl-10 pr-11 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/15 transition-colors"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((prev) => !prev)}
                  aria-label={showPassword ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi'}
                  className="absolute right-2 top-1/2 -translate-y-1/2 flex h-8 w-8 items-center justify-center rounded-md text-slate-500 hover:bg-slate-100 hover:text-slate-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-600"
                >
                  {showPassword ? (
                    <EyeOff className="h-4 w-4" aria-hidden="true" />
                  ) : (
                    <Eye className="h-4 w-4" aria-hidden="true" />
                  )}
                </button>
              </div>
            </div>

            <div className="flex items-center justify-between pt-1">
              <label className="inline-flex items-center gap-2.5 text-sm text-slate-600 cursor-pointer select-none">
                <input
                  type="checkbox"
                  checked={rememberMe}
                  onChange={(e) => setRememberMe(e.target.checked)}
                  className="h-4 w-4 rounded border-slate-300 text-blue-700 focus:ring-blue-600"
                />
                <span>Ingat sesi saya</span>
              </label>
              <span className="text-xs text-slate-500">
                Terpilih: <strong className="font-medium text-slate-700">{selectedAccount.roleLabel}</strong>
              </span>
            </div>

            <button
              type="submit"
              className="w-full h-11 inline-flex items-center justify-center gap-2 rounded-lg bg-blue-700 px-5 text-sm font-semibold text-white hover:bg-blue-800 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-600 focus-visible:ring-offset-2 transition-colors whitespace-nowrap"
            >
              <span>Masuk ke Dashboard</span>
              <ArrowRight className="h-4 w-4" aria-hidden="true" />
            </button>
          </form>

          {/* Role Simulation Switcher */}
          <div className="border-t border-slate-200 pt-6 space-y-3.5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <ShieldCheck className="h-4 w-4 text-blue-700" aria-hidden="true" />
                <h3 className="text-sm font-semibold text-slate-900">
                  Pilih Peran Pengguna (6 Level Akses)
                </h3>
              </div>
              <span className="text-xs text-slate-500">Klik untuk isi atau masuk langsung</span>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
              {USER_ACCOUNTS.map((account) => {
                const isSelected = account.id === selectedDemoId;
                return (
                  <div
                    key={account.id}
                    className={`rounded-lg border p-3 transition-colors ${
                      isSelected
                        ? 'border-blue-600 bg-blue-50/50'
                        : 'border-slate-200 bg-white hover:border-slate-300 hover:bg-slate-50/70'
                    }`}
                  >
                    <div className="flex items-start justify-between gap-2">
                      <button
                        type="button"
                        onClick={() => handleSelectRole(account)}
                        className="text-left flex-1 min-w-0 focus-visible:outline-none"
                      >
                        <div className="flex items-center gap-1.5">
                          <span className="text-sm font-semibold text-slate-900 truncate">
                            {account.roleLabel}
                          </span>
                          {isSelected && (
                            <Check className="h-3.5 w-3.5 text-blue-700 shrink-0" aria-hidden="true" />
                          )}
                        </div>
                        <p className="text-xs text-slate-600 truncate mt-0.5">
                          {account.name} · {account.email}
                        </p>
                      </button>

                      <button
                        type="button"
                        onClick={() => handleQuickLogin(account)}
                        className="shrink-0 rounded-md border border-slate-200 bg-white px-2.5 py-1.5 text-xs font-medium text-slate-700 hover:border-blue-600 hover:text-blue-700 transition-colors whitespace-nowrap focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-600"
                      >
                        Masuk
                      </button>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      </main>
    </div>
  );
};
