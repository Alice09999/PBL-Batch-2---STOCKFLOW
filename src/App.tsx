import { useEffect, useState } from 'react';
import { AiAssistantWidget } from './components/AiAssistantWidget';
import { DashboardView } from './components/DashboardView';
import { EnterpriseTab, EnterpriseWorkspace } from './components/EnterpriseWorkspace';
import { HeaderBar } from './components/HeaderBar';
import { LoginPage } from './components/LoginPage';
import { PhaseTwoPreview } from './components/PhaseTwoPreview';
import { Sidebar } from './components/Sidebar';
import { MODULES, USER_ACCOUNTS } from './data/mockData';
import { api, ApiUser, getStoredToken, setStoredToken } from './lib/api';
import { ModuleId, UserAccount, UserRole } from './types/stockflow';

function mapApiUserToAccount(apiUser: ApiUser): UserAccount {
  const template = USER_ACCOUNTS.find((u) => u.role === (apiUser.role as UserRole));
  return {
    id: String(apiUser.id),
    name: apiUser.name,
    email: apiUser.email,
    password: '',
    role: apiUser.role as UserRole,
    roleLabel: apiUser.role_label,
    department: apiUser.department,
    initials: apiUser.initials,
    focusTitle: template?.focusTitle ?? 'Operasional Enterprise StockFlow',
    focusSummary:
      template?.focusSummary ??
      'Sesi terverifikasi server Laravel Sanctum dengan kontrol akses RBAC PostgreSQL.',
    quickHighlights: template?.quickHighlights ?? [],
  };
}

export default function App() {
  const [apiUser, setApiUser] = useState<ApiUser | null>(null);
  const [checkingSession, setCheckingSession] = useState<boolean>(() => Boolean(getStoredToken()));
  const [activeModule, setActiveModule] = useState<ModuleId>('dashboard');
  const [enterpriseTab, setEnterpriseTab] = useState<EnterpriseTab | null>(null);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  useEffect(() => {
    const token = getStoredToken();
    if (!token) {
      setCheckingSession(false);
      return;
    }

    api
      .me()
      .then((res) => setApiUser(res.user))
      .catch(() => {
        setStoredToken(null, false);
        setApiUser(null);
      })
      .finally(() => setCheckingSession(false));
  }, []);

  const handleLoginSuccess = (user: ApiUser, token: string, rememberMe: boolean) => {
    setStoredToken(token, rememberMe);
    setApiUser(user);
    setActiveModule('dashboard');
    setEnterpriseTab(null);
  };

  const handleLogout = async () => {
    try {
      await api.logout();
    } catch {
      // Ignore logout network error
    } finally {
      setStoredToken(null, false);
      setApiUser(null);
      setEnterpriseTab(null);
    }
  };

  const handleSelectModule = (modId: ModuleId) => {
    const modDef = MODULES.find((m) => m.id === modId);
    if (apiUser && modDef && modDef.accessByRole[apiUser.role as UserRole] === 'none') {
      setActiveModule('dashboard');
      setEnterpriseTab(null);
      return;
    }

    setActiveModule(modId);
    if (modId === 'produk') {
      setEnterpriseTab('products');
    } else if (modId === 'supplier') {
      setEnterpriseTab('suppliers');
    } else if (modId === 'pelanggan') {
      setEnterpriseTab('customers');
    } else if (modId === 'penerimaan') {
      setEnterpriseTab('movements');
    } else if (modId === 'persediaan') {
      setEnterpriseTab('opname');
    } else if (modId === 'pembelian' || modId === 'transfer_gudang' || modId === 'retur') {
      setEnterpriseTab('approvals');
    } else if (modId === 'pembayaran') {
      setEnterpriseTab('payments');
    } else if (modId === 'laporan') {
      setEnterpriseTab('reports');
    } else {
      setEnterpriseTab(null);
    }
  };

  if (checkingSession) {
    return (
      <div className="min-h-screen bg-slate-50 flex items-center justify-center text-sm text-slate-600">
        Memverifikasi sesi Laravel Sanctum...
      </div>
    );
  }

  if (!apiUser) {
    return <LoginPage onLoginSuccess={handleLoginSuccess} />;
  }

  const currentUser = mapApiUserToAccount(apiUser);

  return (
    <div className="min-h-screen bg-slate-50 text-slate-900">
      <Sidebar
        currentUser={currentUser}
        activeModule={activeModule}
        onSelectModule={handleSelectModule}
        onLogout={handleLogout}
        mobileOpen={mobileMenuOpen}
        onCloseMobile={() => setMobileMenuOpen(false)}
      />

      <div className="lg:pl-64 flex flex-col min-h-screen">
        <HeaderBar
          currentUser={currentUser}
          permissions={apiUser.permissions}
          activeModule={activeModule}
          activeEnterpriseTab={enterpriseTab}
          onSelectEnterpriseTab={setEnterpriseTab}
          onOpenMobileMenu={() => setMobileMenuOpen(true)}
          onLogout={handleLogout}
        />

        <main className="flex-1 p-4 sm:p-6 lg:p-8 max-w-[1440px] w-full mx-auto">
          {enterpriseTab ? (
            <EnterpriseWorkspace
              tab={enterpriseTab}
              apiUser={apiUser}
              onBackToDashboard={() => {
                setEnterpriseTab(null);
                setActiveModule('dashboard');
              }}
            />
          ) : activeModule === 'dashboard' ? (
            <DashboardView currentUser={currentUser} />
          ) : (
            <PhaseTwoPreview
              moduleId={activeModule}
              currentUser={currentUser}
              onBackToDashboard={() => setActiveModule('dashboard')}
            />
          )}
        </main>

        <footer className="border-t border-slate-200 bg-white px-4 sm:px-6 lg:px-8 py-4 text-xs text-slate-500 flex flex-wrap items-center justify-between gap-2">
          <span>StockFlow · PT Nusantara Niaga Distribusi</span>
          <span>Enterprise Stack: React + Laravel 12 Sanctum + PostgreSQL 17</span>
        </footer>
      </div>

      <AiAssistantWidget apiUser={apiUser} />
    </div>
  );
}
