import React, { useState, useEffect, useCallback } from 'react';
import { api } from './api/client';
import Navbar from './components/Navbar';
import OracleErrorToast from './components/OracleErrorToast';
import ClientTab from './pages/ClientTab';
import WorkerTab from './pages/WorkerTab';
import AdminTab from './pages/AdminTab';
import AnalyticsTab from './pages/AnalyticsTab';

export default function App() {
  const [activeTab, setActiveTab] = useState('client');

  // Dữ liệu thực thể từ Oracle Database 23ai
  const [clients, setClients] = useState([]);
  const [workers, setWorkers] = useState([]);
  const [staffList, setStaffList] = useState([]);
  const [shifts, setShifts] = useState([]);
  const [bookings, setBookings] = useState([]);
  const [escrowTxns, setEscrowTxns] = useState([]);
  const [incidents, setIncidents] = useState([]);
  const [dashboardData, setDashboardData] = useState(null);

  // Các ID mặc định theo kịch bản bảo vệ đồ án:
  // Client 1: Highlands Coffee Mini | Worker 1: Nguyễn Văn Bình | Staff 1: Trần Bình An
  const [selectedClientId, setSelectedClientId] = useState(1);
  const [selectedWorkerId, setSelectedWorkerId] = useState(1);
  const [selectedStaffId, setSelectedStaffId] = useState(1);

  const [isRefreshing, setIsRefreshing] = useState(false);
  const [dbConnected, setDbConnected] = useState(false);
  const [notification, setNotification] = useState(null);

  /**
   * Hiển thị thông báo phản hồi từ Oracle DB.
   * QUY TẮC: Nếu là lỗi ORA-20xxx (type === 'error'), KHÔNG BAO GIỜ tự động tắt
   * để người dùng chụp ảnh báo cáo đồ án.
   */
  const handleNotify = useCallback((notif) => {
    setNotification(notif);
  }, []);

  /**
   * Đồng bộ toàn bộ dữ liệu liên quan từ FastAPI + Oracle 23ai ngay sau mỗi thao tác
   * mà không cần nhấn F5 trình duyệt.
   */
  const refreshAllData = useCallback(async () => {
    setIsRefreshing(true);
    try {
      const [
        clientsData,
        workersData,
        staffData,
        shiftsData,
        bookingsData,
        escrowData,
        incidentsData,
        analyticsData,
      ] = await Promise.all([
        api.getClients(),
        api.getWorkers(),
        api.getStaff(),
        api.getShifts(),
        api.getBookings(),
        api.getEscrowTransactions(),
        api.getIncidents(),
        api.getAnalyticsDashboard(),
      ]);

      setClients(clientsData || []);
      setWorkers(workersData || []);
      setStaffList(staffData || []);
      setShifts(shiftsData || []);
      setBookings(bookingsData || []);
      setEscrowTxns(escrowData || []);
      setIncidents(incidentsData || []);
      setDashboardData(analyticsData || null);
      setDbConnected(true);
    } catch (err) {
      setDbConnected(false);
      setNotification({
        type: 'error',
        oraCode: err.oraCode || 'DB-CONN-ERR',
        title: 'Chưa thể tải dữ liệu từ FastAPI Backend',
        message: err.message,
        sourceObject: 'http://localhost:8000 (GIGWORK@FREEPDB1)',
      });
    } finally {
      setIsRefreshing(false);
    }
  }, []);

  useEffect(() => {
    refreshAllData();
  }, [refreshAllData]);

  return (
    <div className="min-h-screen flex flex-col bg-[#F8FAFC] text-[#0F172A]">
      {/* Thanh điều hướng 4 Tab chuẩn kịch bản */}
      <Navbar
        activeTab={activeTab}
        setActiveTab={setActiveTab}
        onRefreshAll={refreshAllData}
        isRefreshing={isRefreshing}
        dbConnected={dbConnected}
      />

      {/* Khung thông báo phản hồi từ Oracle DB (Giữ cố định với mọi lỗi ORA-20xxx) */}
      <OracleErrorToast
        notification={notification}
        onClose={() => setNotification(null)}
      />

      {/* Nội dung chính của từng Tab */}
      <main className="flex-1 max-w-7xl w-full mx-auto px-4 sm:px-6 lg:px-8 py-6">
        {activeTab === 'client' && (
          <ClientTab
            clients={clients}
            selectedClientId={selectedClientId}
            setSelectedClientId={setSelectedClientId}
            bookings={bookings}
            escrowTxns={escrowTxns}
            onRefreshAll={refreshAllData}
            onNotify={handleNotify}
          />
        )}

        {activeTab === 'worker' && (
          <WorkerTab
            workers={workers}
            selectedWorkerId={selectedWorkerId}
            setSelectedWorkerId={setSelectedWorkerId}
            shifts={shifts}
            bookings={bookings}
            onRefreshAll={refreshAllData}
            onNotify={handleNotify}
          />
        )}

        {activeTab === 'admin' && (
          <AdminTab
            staffList={staffList}
            selectedStaffId={selectedStaffId}
            setSelectedStaffId={setSelectedStaffId}
            clients={clients}
            workers={workers}
            incidents={incidents}
            onRefreshAll={refreshAllData}
            onNotify={handleNotify}
          />
        )}

        {activeTab === 'analytics' && (
          <AnalyticsTab
            dashboardData={dashboardData}
            loading={isRefreshing}
          />
        )}
      </main>

      {/* Footer thông tin kiến trúc hệ thống */}
      <footer className="bg-white border-t border-[#E2E8F0] py-3.5 px-4 sm:px-6 lg:px-8 text-xs text-slate-500">
        <div className="max-w-7xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-2">
          <div>
            <strong>ShiftConnect Enterprise</strong> — Đồ án Hệ Quản trị Cơ sở dữ liệu (Đề tài 14)
          </div>
          <div className="font-mono text-[11px] text-slate-500">
            Oracle Database 23ai • PL/SQL Packages • Compound Trigger • AI Vector (384-dim) • Property Graph
          </div>
        </div>
      </footer>
    </div>
  );
}
