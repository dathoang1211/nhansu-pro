import { Routes, Route, Navigate } from 'react-router-dom'
import { useAuth } from './context/AuthContext'
import MainLayout from './components/layout/MainLayout'
import LoginPage from './pages/auth/LoginPage'
import DashboardPage from './pages/dashboard/DashboardPage'

// Lazy load các module (sẽ thêm dần)
// import SchedulePage from './pages/schedule/SchedulePage'
// import AttendancePage from './pages/attendance/AttendancePage'
// import LeavePage from './pages/leave/LeavePage'
// import MedicinePage from './pages/medicine/MedicinePage'
// import UsersPage from './pages/users/UsersPage'
// import ConfigPage from './pages/config/ConfigPage'

function PrivateRoute({ children }) {
  const { user, loading } = useAuth()
  if (loading) return <LoadingScreen />
  if (!user) return <Navigate to="/dang-nhap" replace />
  return children
}

function LoadingScreen() {
  return (
    <div className="min-h-screen bg-surface-50 flex items-center justify-center">
      <div className="text-center">
        <div className="w-10 h-10 border-2 border-primary-600 border-t-transparent rounded-full animate-spin mx-auto mb-3" />
        <p className="text-sm text-surface-500">Đang tải...</p>
      </div>
    </div>
  )
}

export default function App() {
  const { user, loading } = useAuth()

  if (loading) return <LoadingScreen />

  return (
    <Routes>
      <Route path="/dang-nhap" element={user ? <Navigate to="/" replace /> : <LoginPage />} />

      <Route path="/" element={
        <PrivateRoute>
          <MainLayout />
        </PrivateRoute>
      }>
        <Route index element={<DashboardPage />} />
        {/* Sẽ thêm dần theo từng module:
        <Route path="lich-lam-viec" element={<SchedulePage />} />
        <Route path="cham-cong" element={<AttendancePage />} />
        <Route path="nghi-phep" element={<LeavePage />} />
        <Route path="muon-thuoc" element={<MedicinePage />} />
        <Route path="nguoi-dung" element={<UsersPage />} />
        <Route path="cau-hinh" element={<ConfigPage />} />
        */}
      </Route>

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  )
}
