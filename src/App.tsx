import { useEffect, useState } from 'react';
import { DashboardView } from './components/DashboardView';
import { HeaderBar } from './components/HeaderBar';
import { LoginPage } from './components/LoginPage';
import { PhaseTwoPreview } from './components/PhaseTwoPreview';
import { RoleMatrixModal } from './components/RoleMatrixModal';
import { Sidebar } from './components/Sidebar';
import { USER_ACCOUNTS } from './data/mockData';
import { ModuleId, UserAccount, UserRole } from './types/stockflow';

const STORAGE_KEY = 'stockflow_session_user_id';

export default function App() {
  const [currentUser, setCurrentUser] = useState<UserAccount | null>(() => {
    try {
      const savedId = localStorage.getItem(STORAGE_KEY);
      if (savedId) {
        return USER_ACCOUNTS.find((u) => u.id === savedId) ?? null;
      }
    } catch {
      // Ignore storage access errors
    }
    return null;
  });

  const [activeModule, setActiveModule] = useState<ModuleId>('dashboard');
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [roleMatrixOpen, setRoleMatrixOpen] = useState(false);

  useEffect(() => {
    if (!currentUser) {
      setActiveModule('dashboard');
      setMobileMenuOpen(false);
      setRoleMatrixOpen(false);
    }
  }, [currentUser]);

  const handleLoginSuccess = (user: UserAccount, rememberMe: boolean) => {
    setCurrentUser(user);
    setActiveModule('dashboard');
    try {
      if (rememberMe) {
        localStorage.setItem(STORAGE_KEY, user.id);
      } else {
        localStorage.removeItem(STORAGE_KEY);
      }
    } catch {
      // Ignore storage access errors
    }
  };

  const handleLogout = () => {
    setCurrentUser(null);
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch {
      // Ignore storage access errors
    }
  };

  const handleSwitchRole = (role: UserRole) => {
    const matched = USER_ACCOUNTS.find((u) => u.role === role);
    if (!matched) return;
    setCurrentUser(matched);
    try {
      if (localStorage.getItem(STORAGE_KEY)) {
        localStorage.setItem(STORAGE_KEY, matched.id);
      }
    } catch {
      // Ignore storage access errors
    }
  };

  if (!currentUser) {
    return <LoginPage onLoginSuccess={handleLoginSuccess} />;
  }

  return (
    <div className="min-h-screen bg-slate-50 text-slate-900">
      <Sidebar
        currentUser={currentUser}
        activeModule={activeModule}
        onSelectModule={setActiveModule}
        onOpenRoleMatrix={() => setRoleMatrixOpen(true)}
        onLogout={handleLogout}
        mobileOpen={mobileMenuOpen}
        onCloseMobile={() => setMobileMenuOpen(false)}
      />

      <div className="lg:pl-64 flex flex-col min-h-screen">
        <HeaderBar
          currentUser={currentUser}
          activeModule={activeModule}
          onOpenMobileMenu={() => setMobileMenuOpen(true)}
          onSwitchRole={handleSwitchRole}
          onLogout={handleLogout}
        />

        <main className="flex-1 p-4 sm:p-6 lg:p-8 max-w-[1440px] w-full mx-auto">
          {activeModule === 'dashboard' ? (
            <DashboardView currentUser={currentUser} />
          ) : (
            <PhaseTwoPreview
              moduleId={activeModule}
              currentUser={currentUser}
              onBackToDashboard={() => setActiveModule('dashboard')}
              onOpenRoleMatrix={() => setRoleMatrixOpen(true)}
            />
          )}
        </main>

        <footer className="border-t border-slate-200 bg-white px-4 sm:px-6 lg:px-8 py-4 text-xs text-slate-500 flex flex-wrap items-center justify-between gap-2">
          <span>StockFlow · PT Nusantara Niaga Distribusi</span>
          <span>Tahap 1: Otentikasi Pengguna &amp; Dashboard Analitik</span>
        </footer>
      </div>

      <RoleMatrixModal
        open={roleMatrixOpen}
        currentRole={currentUser.role}
        onClose={() => setRoleMatrixOpen(false)}
      />
    </div>
  );
}
