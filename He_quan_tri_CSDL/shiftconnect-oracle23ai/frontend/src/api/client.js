const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000';

/**
 * Định dạng tiền tệ chuẩn Việt Nam (ví dụ: 160.000 đ)
 */
export function formatVND(amount) {
  const num = Number(amount || 0);
  return new Intl.NumberFormat('vi-VN').format(Math.round(num)) + ' đ';
}

/**
 * Định dạng ngày giờ rõ ràng: DD/MM/YYYY HH:mm
 */
export function formatDateTime(dateInput) {
  if (!dateInput) return '—';
  const d = new Date(dateInput);
  if (isNaN(d.getTime())) return String(dateInput);
  const pad = (n) => String(n).padStart(2, '0');
  return `${pad(d.getDate())}/${pad(d.getMonth() + 1)}/${d.getFullYear()} ${pad(d.getHours())}:${pad(d.getMinutes())}`;
}

/**
 * Tách mã lỗi ORA-20xxx và nội dung thông báo tiếng Việt từ phản hồi FastAPI
 */
export function parseOracleError(rawDetail, fallbackCode = null) {
  const text = String(rawDetail || 'Lỗi kết nối hoặc truy vấn Oracle Database 23ai');
  const match = text.match(/\[?(ORA-\d{5})\]?:?\s*(.*)/i);
  if (match) {
    return {
      oraCode: match[1].toUpperCase(),
      message: match[2].trim() || text,
      raw: text,
      isTriggerOverlap: match[1].toUpperCase() === 'ORA-20001' || text.includes('trùng khung giờ'),
    };
  }

  // Fallback nhận diện mã lỗi ORA-20xxx theo thông điệp tiếng Việt trong Package/Trigger
  let inferredCode = fallbackCode || 'ORA-20000';
  if (text.includes('trùng khung giờ')) inferredCode = 'ORA-20001';
  else if (text.includes('Doanh nghiệp chưa được xác thực KYC')) inferredCode = 'ORA-20011';
  else if (text.includes('Số dư ví hiện tại')) inferredCode = 'ORA-20013';
  else if (text.includes('Tài khoản sinh viên chưa được duyệt KYC')) inferredCode = 'ORA-20021';
  else if (text.includes('Điểm uy tín của sinh viên quá thấp')) inferredCode = 'ORA-20022';
  else if (text.includes('đã đủ số lượng nhân sự')) inferredCode = 'ORA-20025';
  else if (text.includes('đã đăng ký ca làm việc này rồi')) inferredCode = 'ORA-20026';

  return {
    oraCode: inferredCode,
    message: text,
    raw: `${inferredCode}: ${text}`,
    isTriggerOverlap: inferredCode === 'ORA-20001',
  };
}

async function request(endpoint, options = {}) {
  const url = `${API_BASE_URL}${endpoint}`;
  const config = {
    headers: {
      'Content-Type': 'application/json',
      ...(options.headers || {}),
    },
    ...options,
  };

  let response;
  try {
    response = await fetch(url, config);
  } catch (networkErr) {
    const err = new Error('Không thể kết nối tới FastAPI Backend (http://localhost:8000). Vui lòng kiểm tra server đang chạy.');
    err.oraCode = 'NET-ERR';
    err.oracleInfo = {
      oraCode: 'NET-ERR',
      message: err.message,
      raw: err.message,
      isTriggerOverlap: false,
    };
    throw err;
  }

  const data = await response.json().catch(() => ({}));

  if (!response.ok) {
    const detail = data?.detail || data?.message || `HTTP Error ${response.status}`;
    const parsed = parseOracleError(detail, data?.ora_code ? `ORA-${data.ora_code}` : null);
    const error = new Error(parsed.message);
    error.status = response.status;
    error.oraCode = parsed.oraCode;
    error.oracleInfo = parsed;
    throw error;
  }

  return data;
}

export const api = {
  // Health check
  getHealth: () => request('/'),

  // Entities (Workers, Clients, Staff & Native JSON Metadata)
  getWorkers: (kycStatus) =>
    request(`/api/entities/workers${kycStatus ? `?kyc_status=${encodeURIComponent(kycStatus)}` : ''}`),
  getClients: (kycStatus) =>
    request(`/api/entities/clients${kycStatus ? `?kyc_status=${encodeURIComponent(kycStatus)}` : ''}`),
  getStaff: () => request('/api/entities/staff'),
  getWorkerMetadata: (workerId) => request(`/api/entities/workers/${workerId}/metadata`),
  getClientMetadata: (clientId) => request(`/api/entities/clients/${clientId}/metadata`),

  // Shifts, Bookings, Semantic Search & Escrow
  getShifts: (statusFilter, category) => {
    const params = new URLSearchParams();
    if (statusFilter) params.set('status_filter', statusFilter);
    if (category) params.set('category', category);
    const qs = params.toString();
    return request(`/api/shifts${qs ? `?${qs}` : ''}`);
  },
  createShift: (payload) =>
    request('/api/shifts', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  semanticSearchShifts: (queryText) =>
    request(`/api/shifts/semantic-search?q=${encodeURIComponent(queryText)}`),
  applyShift: (payload) =>
    request('/api/shifts/apply', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  getBookings: () => request('/api/shifts/bookings'),
  getEscrowTransactions: () => request('/api/escrow'),

  // Admin KYC & Incident Penalties
  approveClientKyc: (payload) =>
    request('/api/admin/approve-client', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  approveWorkerKyc: (payload) =>
    request('/api/admin/approve-worker', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  rejectKyc: (payload) =>
    request('/api/admin/reject-kyc', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  reportNoShow: (payload) =>
    request('/api/admin/report-no-show', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  getIncidents: () => request('/api/admin/incidents'),

  // Analytics & Oracle 23ai Property Graph
  getAnalyticsDashboard: () => request('/api/analytics/dashboard'),
};
