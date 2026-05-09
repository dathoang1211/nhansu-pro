import { useState } from 'react'
import { Outlet, NavLink, useNavigate } from 'react-router-dom'
import { useAuth } from '../../context/AuthContext'
import {
  LayoutDashboard, CalendarDays, ClipboardCheck,
  FileText, Pill, Users, Settings, LogOut,
  Menu, X, Bell, ChevronDown, Building2
} from 'lucide-react'
import toast from 'react-hot-toast'

const NAV_ITEMS = [
  { to: '/',                icon: LayoutDashboard,  label: 'Tổng quan',        exact: true },
  { to: '/lich-lam-viec',  icon: CalendarDays,      label: 'Lịch làm việc' },
  { to: '/cham-cong',      icon: ClipboardCheck,    label: 'Chấm công' },
  { to: '/nghi-phep',      icon: FileText,          label: 'Đăng ký nghỉ / OT' },
  { to: '/muon-thuoc',     icon: Pill,              label: 'Sổ mượn thuốc' },
]

const NAV_ADMIN = [
  { to: '/nguoi-dung',     icon: Users,             label: 'Quản lý tài khoản' },
  { to: '/cau-hinh',       icon: Settings,          label: 'Danh mục & Cấu hình' },
]

export default function MainLayout() {
  const { profile, signOut, isAdmin } = useAuth()
  const navigate = useNavigate()
  const [sidebarOpen, setSidebarOpen] = useState(false)
  const [userMenuOpen, setUserMenuOpen] = useState(false)

  async function handleLogout() {
    await signOut()
    toast.success('Đã đăng xuất')
    navigate('/dang-nhap')
  }

  const getRoleLabel = (role) => {
    const map = { admin: 'Quản trị viên', manager: 'Quản lý', staff: 'Nhân viên' }
    return map[role] || 'Nhân viên'
  }

  return (
    <div className="flex h-screen overflow-hidden bg-surface-50">
      {/* Overlay mobile */}
      {sidebarOpen && (
        <div className="fixed inset-0 bg-black/30 z-20 lg:hidden" onClick={() => setSidebarOpen(false)} />
      )}

      {/* Sidebar */}
      <aside className={`
        fixed lg:static inset-y-0 left-0 z-30 w-64 bg-white border-r border-surface-100 flex flex-col
        transition-transform duration-200 lg:translate-x-0
        ${sidebarOpen ? 'translate-x-0' : '-translate-x-full'}
      `}>
        {/* Logo */}
        <div className="flex items-center gap-3 px-5 py-5 border-b border-surface-100">
          <div className="w-9 h-9 bg-primary-600 rounded-xl flex items-center justify-center flex-shrink-0">
            <Building2 size={18} className="text-white" />
          </div>
          <div>
            <div className="font-display font-bold text-surface-900 text-base leading-none">NhânSự Pro</div>
            <div className="text-xs text-surface-400 mt-0.5">Hệ thống quản lý nhân sự</div>
          </div>
          <button className="ml-auto lg:hidden text-surface-400" onClick={() => setSidebarOpen(false)}>
            <X size={18} />
          </button>
        </div>

        {/* Nav chính */}
        <nav className="flex-1 overflow-y-auto p-3 space-y-0.5">
          <p className="text-xs font-semibold text-surface-400 uppercase tracking-wide px-3 mb-2 mt-2">Chức năng</p>
          {NAV_ITEMS.map(({ to, icon: Icon, label, exact }) => (
            <NavLink
              key={to}
              to={to}
              end={exact}
              onClick={() => setSidebarOpen(false)}
              className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}
            >
              <Icon size={16} />
              <span>{label}</span>
            </NavLink>
          ))}

          {isAdmin && (
            <>
              <p className="text-xs font-semibold text-surface-400 uppercase tracking-wide px-3 mb-2 mt-5">Quản trị</p>
              {NAV_ADMIN.map(({ to, icon: Icon, label }) => (
                <NavLink
                  key={to}
                  to={to}
                  onClick={() => setSidebarOpen(false)}
                  className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}
                >
                  <Icon size={16} />
                  <span>{label}</span>
                </NavLink>
              ))}
            </>
          )}
        </nav>

        {/* User info bottom */}
        <div className="p-3 border-t border-surface-100">
          <div className="relative">
            <button
              onClick={() => setUserMenuOpen(!userMenuOpen)}
              className="w-full flex items-center gap-3 p-2.5 rounded-xl hover:bg-surface-50 transition-colors"
            >
              <div className="w-8 h-8 bg-primary-100 rounded-lg flex items-center justify-center flex-shrink-0">
                <span className="text-xs font-bold text-primary-700">
                  {profile?.ho_ten?.charAt(0) || 'U'}
                </span>
              </div>
              <div className="flex-1 text-left min-w-0">
                <p className="text-sm font-medium text-surface-800 truncate">{profile?.ho_ten || 'Người dùng'}</p>
                <p className="text-xs text-surface-400">{getRoleLabel(profile?.vai_tro)}</p>
              </div>
              <ChevronDown size={14} className={`text-surface-400 transition-transform ${userMenuOpen ? 'rotate-180' : ''}`} />
            </button>

            {userMenuOpen && (
              <div className="absolute bottom-full left-0 right-0 mb-1 bg-white border border-surface-100 rounded-xl shadow-card-hover overflow-hidden">
                <button
                  onClick={handleLogout}
                  className="w-full flex items-center gap-2 px-4 py-3 text-sm text-red-600 hover:bg-red-50 transition-colors"
                >
                  <LogOut size={14} />
                  Đăng xuất
                </button>
              </div>
            )}
          </div>
        </div>
      </aside>

      {/* Main content */}
      <div className="flex-1 flex flex-col min-w-0 overflow-hidden">
        {/* Header */}
        <header className="bg-white border-b border-surface-100 px-4 lg:px-6 py-3.5 flex items-center gap-4 flex-shrink-0">
          <button
            className="lg:hidden text-surface-500 hover:text-surface-700"
            onClick={() => setSidebarOpen(true)}
          >
            <Menu size={20} />
          </button>
          <div className="flex-1" />
          <button className="relative w-9 h-9 flex items-center justify-center rounded-xl hover:bg-surface-50 text-surface-500 hover:text-surface-700 transition-colors">
            <Bell size={18} />
            <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-red-500 rounded-full" />
          </button>
        </header>

        {/* Page content */}
        <main className="flex-1 overflow-y-auto p-4 lg:p-6 animate-fade-in">
          <Outlet />
        </main>
      </div>
    </div>
  )
}
