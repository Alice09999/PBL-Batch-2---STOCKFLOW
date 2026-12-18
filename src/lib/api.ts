export const TOKEN_STORAGE_KEY = 'stockflow_api_token';

export interface ApiUser {
  id: number;
  name: string;
  email: string;
  role: string;
  role_label: string;
  department: string;
  initials: string;
  last_login_at: string | null;
  two_factor_enabled?: boolean;
  permissions: Record<string, 'full' | 'view' | 'none'>;
}

export interface PaginatedResponse<T> {
  data: T[];
  current_page: number;
  last_page: number;
  per_page: number;
  total: number;
}

export interface ApiProduct {
  id: number;
  sku: string;
  name: string;
  category: string;
  warehouse_id: string;
  stock_qty: number;
  min_stock: number;
  unit: string;
  unit_price: string;
  supplier_name: string | null;
  deleted_at: string | null;
  warehouse?: { id: string; name: string; city: string };
}

export interface ApiApproval {
  id: number;
  code: string;
  type: 'po' | 'transfer' | 'retur';
  title: string;
  partner_name: string;
  warehouse_id: string;
  amount: string;
  units: number;
  status: 'draft' | 'pending_approval' | 'approved' | 'rejected';
  notes: string | null;
  attachment_name?: string | null;
  requested_by: number;
  submitted_at: string | null;
  approved_by: number | null;
  reviewed_at: string | null;
  review_note: string | null;
  warehouse?: { id: string; name: string; city: string };
  requester?: { id: number; name: string; email: string; role: string; role_label: string };
  approver?: { id: number; name: string; email: string; role: string; role_label: string } | null;
}

export interface ApiAuditLog {
  id: number;
  sequence_no: number;
  actor_id: number | null;
  actor_email: string | null;
  actor_role: string | null;
  event_type: string;
  module: string;
  entity_type: string | null;
  entity_id: string | null;
  ip_address: string | null;
  payload: Record<string, unknown> | null;
  prev_hash: string;
  record_hash: string;
  created_at: string;
}

export interface ApiBackupItem {
  filename: string;
  size_bytes: number;
  created_at: string;
  sha256: string | null;
}

export interface ApiPayment {
  id: number;
  invoice_no: string;
  direction: 'receivable' | 'payable';
  party_name: string;
  warehouse_id: string;
  total_amount: string;
  paid_amount: string;
  due_date: string;
  status: 'unpaid' | 'partial' | 'paid' | 'overdue';
  payment_method: string | null;
  paid_at: string | null;
  warehouse?: { id: string; name: string; city: string };
}

export interface ApiPaymentsResponse extends PaginatedResponse<ApiPayment> {
  summary: {
    total_receivable_outstanding: number;
    total_payable_outstanding: number;
    total_overdue: number;
    total_settled: number;
  };
}

export interface ApiExecutiveReport {
  generated_at: string;
  warehouses: Array<{
    id: string;
    name: string;
    city: string;
    capacity_units: number;
    sku_count: number;
    total_units: number;
    stock_value: string;
    low_stock_count: number;
  }>;
  categories: Array<{
    category: string;
    sku_count: number;
    total_units: number;
    stock_value: string;
  }>;
  approvals_by_type: Array<{
    type: string;
    status: string;
    total: number;
    total_amount: string;
  }>;
  payment_stats: Array<{
    direction: string;
    status: string;
    count: number;
    outstanding: string;
  }>;
  audit_total_records: number;
}

export interface ApiStockMovement {
  id: number;
  reference_no: string;
  movement_type: 'inbound' | 'outbound' | 'opname';
  product_id: number;
  warehouse_id: string;
  qty_before: number;
  qty_change: number;
  qty_after: number;
  notes: string | null;
  created_at: string;
  product?: { id: number; sku: string; name: string; unit: string };
  warehouse?: { id: string; name: string; city: string };
  recorder?: { id: number; name: string; role_label: string };
}

export interface ApiSupplier {
  name: string;
  sku_count: number;
  total_units: number;
  low_stock_sku: number;
  outstanding_ap: number;
}

export interface ApiCustomer {
  name: string;
  invoice_count: number;
  total_billed: number;
  total_paid: number;
  outstanding_ar: number;
  overdue_count: number;
}

export interface ApiManagedUser {
  id: number;
  name: string;
  email: string;
  role: string;
  role_label: string;
  department: string;
  is_active: boolean;
  failed_login_attempts: number;
  locked_until: string | null;
  last_login_at: string | null;
}

export interface ApiNotificationItem {
  id: string;
  severity: 'warning' | 'danger' | 'info';
  title: string;
  detail: string;
  tab: string;
}

export interface ApiLoginHistoryItem {
  sequence_no: number;
  event_type: string;
  ip_address: string | null;
  user_agent: string | null;
  created_at: string;
}

export function getStoredToken(): string | null {
  try {
    return localStorage.getItem(TOKEN_STORAGE_KEY) || sessionStorage.getItem(TOKEN_STORAGE_KEY);
  } catch {
    return null;
  }
}

export function setStoredToken(token: string | null, remember: boolean): void {
  try {
    localStorage.removeItem(TOKEN_STORAGE_KEY);
    sessionStorage.removeItem(TOKEN_STORAGE_KEY);
    if (token) {
      if (remember) {
        localStorage.setItem(TOKEN_STORAGE_KEY, token);
      } else {
        sessionStorage.setItem(TOKEN_STORAGE_KEY, token);
      }
    }
  } catch {
    // Ignore storage errors
  }
}

async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  const token = getStoredToken();
  const headers: Record<string, string> = {
    Accept: 'application/json',
    ...(options.body ? { 'Content-Type': 'application/json' } : {}),
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
    ...(options.headers as Record<string, string> | undefined),
  };

  const res = await fetch(`/api${path}`, { ...options, headers });
  const data = await res.json().catch(() => ({}));

  if (!res.ok) {
    throw new Error(data.message || `Request gagal (${res.status})`);
  }

  return data as T;
}

export const api = {
  login: (email: string, password: string, otp_code?: string) =>
    request<{
      token?: string;
      user?: ApiUser;
      requires_2fa?: boolean;
      message?: string;
      dev_otp_code?: string | null;
    }>('/auth/login', {
      method: 'POST',
      body: JSON.stringify(otp_code ? { email, password, otp_code } : { email, password }),
    }),

  me: () => request<{ user: ApiUser }>('/auth/me'),

  logout: () => request<{ message: string }>('/auth/logout', { method: 'POST' }),

  logoutAll: () =>
    request<{ message: string; revoked_tokens: number }>('/auth/logout-all', { method: 'POST' }),

  toggleTwoFactor: (enabled: boolean) =>
    request<{ two_factor_enabled: boolean; message: string }>('/auth/two-factor', {
      method: 'POST',
      body: JSON.stringify({ enabled }),
    }),

  forgotPassword: (email: string) =>
    request<{ message: string; dev_reset_token?: string | null }>('/auth/forgot-password', {
      method: 'POST',
      body: JSON.stringify({ email }),
    }),

  resetPasswordWithToken: (email: string, token: string, password: string) =>
    request<{ message: string }>('/auth/reset-password', {
      method: 'POST',
      body: JSON.stringify({ email, token, password }),
    }),

  getLoginHistory: () => request<{ history: ApiLoginHistoryItem[] }>('/auth/login-history'),

  getNotifications: () =>
    request<{
      count: number;
      unread?: boolean;
      preferences?: { approvals: boolean; low_stock: boolean; overdue: boolean };
      notifications: ApiNotificationItem[];
    }>('/notifications'),

  markNotificationsRead: () =>
    request<{ message: string }>('/notifications/read', { method: 'POST' }),

  updateNotificationPreferences: (prefs: { approvals: boolean; low_stock: boolean; overdue: boolean }) =>
    request<{ preferences: { approvals: boolean; low_stock: boolean; overdue: boolean }; message: string }>(
      '/notifications/preferences',
      { method: 'POST', body: JSON.stringify(prefs) }
    ),

  exportMyData: () => request<Record<string, unknown>>('/auth/my-data-export'),

  sendMagicLink: (email: string) =>
    request<{ message: string; dev_magic_token?: string | null }>('/auth/magic-link', {
      method: 'POST',
      body: JSON.stringify({ email }),
    }),

  getTrustedDevices: () =>
    request<{ devices: Array<{ id: number; device_name: string; ip_address: string | null; last_seen_at: string }> }>(
      '/auth/trusted-devices'
    ),

  registerTrustedDevice: (device_name: string) =>
    request<{ id: number; device_name: string }>('/auth/trusted-devices', {
      method: 'POST',
      body: JSON.stringify({ device_name }),
    }),

  revokeTrustedDevice: (id: number) =>
    request<{ message: string }>(`/auth/trusted-devices/${id}`, { method: 'DELETE' }),

  getExternalIdentities: () =>
    request<{ identities: Array<{ id: number; provider: string; provider_user_id: string; provider_email: string }> }>(
      '/auth/external-identities'
    ),

  linkExternalIdentity: (provider: 'sso_local' | 'google_sim' | 'github_sim', provider_user_id: string, provider_email: string) =>
    request<{ id: number; provider: string }>('/auth/external-identities', {
      method: 'POST',
      body: JSON.stringify({ provider, provider_user_id, provider_email }),
    }),

  unlinkExternalIdentity: (id: number) =>
    request<{ message: string }>(`/auth/external-identities/${id}`, { method: 'DELETE' }),

  askAi: (question: string) =>
    request<{ answer: string; engine: string; role_scope: string }>('/ai/ask', {
      method: 'POST',
      body: JSON.stringify({ question }),
    }),

  changePassword: (current_password: string, new_password: string) =>
    request<{ message: string }>('/auth/change-password', {
      method: 'POST',
      body: JSON.stringify({ current_password, new_password }),
    }),

  getTokens: () =>
    request<{
      tokens: Array<{
        id: number;
        name: string;
        last_used_at: string | null;
        expires_at: string | null;
        created_at: string;
      }>;
    }>('/auth/tokens'),

  createApiToken: (name: string) =>
    request<{ name: string; plain_text_token: string }>('/auth/tokens', {
      method: 'POST',
      body: JSON.stringify({ name }),
    }),

  revokeApiToken: (id: number) =>
    request<{ message: string }>(`/auth/tokens/${id}`, {
      method: 'DELETE',
    }),

  getApprovalComments: (id: number) =>
    request<{
      comments: Array<{
        id: number;
        comment: string;
        created_at: string;
        user?: { id: number; name: string; role_label: string };
      }>;
    }>(`/approvals/${id}/comments`),

  addApprovalComment: (id: number, comment: string) =>
    request<{
      id: number;
      comment: string;
      created_at: string;
      user?: { id: number; name: string; role_label: string };
    }>(`/approvals/${id}/comments`, {
      method: 'POST',
      body: JSON.stringify({ comment }),
    }),

  getProducts: (params: URLSearchParams) =>
    request<PaginatedResponse<ApiProduct>>(`/products?${params.toString()}`),

  softDeleteProduct: (id: number) =>
    request<{ message: string }>(`/products/${id}`, { method: 'DELETE' }),

  restoreProduct: (id: number) =>
    request<{ message: string; product: ApiProduct }>(`/products/${id}/restore`, { method: 'POST' }),

  importProductsCsv: (csv_text: string) =>
    request<{ imported: number; error_count: number; errors: Array<{ row: number; reason: string }>; message: string }>(
      '/products/import',
      { method: 'POST', body: JSON.stringify({ csv_text }) }
    ),

  uploadApprovalAttachment: async (id: number, file: File) => {
    const token = getStoredToken();
    const form = new FormData();
    form.append('attachment', file);
    const res = await fetch(`/api/approvals/${id}/attachment`, {
      method: 'POST',
      headers: token ? { Authorization: `Bearer ${token}`, Accept: 'application/json' } : { Accept: 'application/json' },
      body: form,
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(data.message || 'Gagal mengunggah lampiran');
    return data as { attachment_name: string; message: string };
  },

  downloadApprovalAttachment: async (id: number, filename: string) => {
    const token = getStoredToken();
    const res = await fetch(`/api/approvals/${id}/attachment`, {
      headers: token ? { Authorization: `Bearer ${token}` } : {},
    });
    if (!res.ok) throw new Error('Lampiran tidak ditemukan');
    const blob = await res.blob();
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    a.click();
    URL.revokeObjectURL(url);
  },

  getReportFavorites: () =>
    request<{ favorites: Array<{ id: number; name: string; module: string; filters: Record<string, string> }> }>(
      '/reports/favorites'
    ),

  saveReportFavorite: (name: string, filters: Record<string, string>) =>
    request<{ id: number; name: string }>('/reports/favorites', {
      method: 'POST',
      body: JSON.stringify({ name, module: 'reports', filters }),
    }),

  deleteReportFavorite: (id: number) =>
    request<{ message: string }>(`/reports/favorites/${id}`, { method: 'DELETE' }),

  getPeriods: () =>
    request<{ periods: Array<{ id: number; period_ym: string; is_closed: boolean; closed_at: string | null; notes: string | null }> }>(
      '/periods'
    ),

  closePeriod: (period_ym: string, notes?: string) =>
    request<{ message: string; period_ym: string }>('/periods/close', {
      method: 'POST',
      body: JSON.stringify({ period_ym, notes }),
    }),

  reopenPeriod: (period_ym: string) =>
    request<{ message: string }>(`/periods/${period_ym}/reopen`, { method: 'POST' }),

  getApprovals: (params: URLSearchParams) =>
    request<PaginatedResponse<ApiApproval>>(`/approvals?${params.toString()}`),

  createApproval: (payload: {
    type: 'po' | 'transfer' | 'retur';
    title: string;
    partner_name: string;
    warehouse_id: string;
    amount: number;
    units: number;
    notes?: string;
    submit_now?: boolean;
  }) =>
    request<ApiApproval>('/approvals', {
      method: 'POST',
      headers: {
        'Idempotency-Key':
          typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function'
            ? crypto.randomUUID()
            : `req-${Date.now()}-${Math.random().toString(36).slice(2)}`,
      },
      body: JSON.stringify(payload),
    }),

  approveRequest: (id: number, review_note?: string) =>
    request<ApiApproval>(`/approvals/${id}/approve`, {
      method: 'POST',
      body: JSON.stringify({ review_note }),
    }),

  rejectRequest: (id: number, review_note: string) =>
    request<ApiApproval>(`/approvals/${id}/reject`, {
      method: 'POST',
      body: JSON.stringify({ review_note }),
    }),

  getAuditLogs: (params: URLSearchParams) =>
    request<PaginatedResponse<ApiAuditLog>>(`/audit-logs?${params.toString()}`),

  verifyAuditChain: () =>
    request<{
      valid: boolean;
      checked_count: number;
      broken_sequence: number | null;
      reason: string | null;
    }>('/audit-logs/verify'),

  getBackups: () => request<{ backups: ApiBackupItem[] }>('/backups'),

  createBackup: () => request<ApiBackupItem>('/backups', { method: 'POST' }),

  verifyBackup: (filename: string) =>
    request<{
      filename: string;
      valid: boolean;
      expected_sha256: string | null;
      actual_sha256: string;
    }>(`/backups/${encodeURIComponent(filename)}/verify`, { method: 'POST' }),

  getPayments: (params: URLSearchParams) =>
    request<ApiPaymentsResponse>(`/payments?${params.toString()}`),

  markPaymentPaid: (id: number, payment_method: string, amount?: number) =>
    request<ApiPayment>(`/payments/${id}/mark-paid`, {
      method: 'POST',
      body: JSON.stringify({ payment_method, ...(amount !== undefined ? { amount } : {}) }),
    }),

  getExecutiveReport: () => request<ApiExecutiveReport>('/reports/executive'),

  getDashboardSummary: (warehouseId = 'all') =>
    request<{
      total_sku: number;
      total_units: number;
      total_stock_value: number;
      low_stock_count: number;
      approvals: {
        draft: number;
        pending_approval: number;
        approved: number;
        rejected: number;
      };
      warehouse_approvals?: {
        pending_approval: number;
        approved: number;
      };
      po_approvals?: {
        pending_approval: number;
        approved: number;
      };
      retur_approvals?: {
        pending_approval: number;
        approved: number;
      };
      payable_outstanding?: number;
      receivable_outstanding?: number;
      overdue_outstanding?: number;
      audit_log_count: number;
      backup_count?: number;
      warehouses: Array<{
        id: string;
        name: string;
        city: string;
        capacity_units: number;
        sku_count: number;
        total_units: number;
        stock_value: string;
      }>;
      cached_at: string;
    }>(`/dashboard/summary?warehouse_id=${encodeURIComponent(warehouseId)}`),

  getStockMovements: (params: URLSearchParams) =>
    request<PaginatedResponse<ApiStockMovement>>(`/stock-movements?${params.toString()}`),

  createStockMovement: (payload: {
    movement_type: 'inbound' | 'outbound' | 'opname';
    product_id: number;
    qty: number;
    notes?: string;
  }) =>
    request<ApiStockMovement>('/stock-movements', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  getSuppliers: () => request<{ suppliers: ApiSupplier[] }>('/suppliers'),

  getCustomers: () => request<{ customers: ApiCustomer[] }>('/customers'),

  getUsers: () => request<{ users: ApiManagedUser[] }>('/users'),

  createUser: (payload: {
    name: string;
    email: string;
    role: string;
    department: string;
    password: string;
  }) =>
    request<ApiManagedUser>('/users', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  toggleUserActive: (id: number) =>
    request<ApiManagedUser>(`/users/${id}/toggle-active`, { method: 'POST' }),

  unlockUser: (id: number) =>
    request<ApiManagedUser>(`/users/${id}/unlock`, { method: 'POST' }),

  resetUserPassword: (id: number, password: string) =>
    request<{ message: string }>(`/users/${id}/reset-password`, {
      method: 'POST',
      body: JSON.stringify({ password }),
    }),

  downloadBackup: async (filename: string) => {
    const token = getStoredToken();
    const res = await fetch(`/api/backups/${encodeURIComponent(filename)}/download`, {
      headers: token ? { Authorization: `Bearer ${token}` } : {},
    });
    if (!res.ok) {
      throw new Error(`Gagal mengunduh backup (${res.status})`);
    }
    const blob = await res.blob();
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
  },
};
