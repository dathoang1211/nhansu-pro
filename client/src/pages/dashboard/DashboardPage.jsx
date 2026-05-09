import { useEffect, useState } from 'react'
import { useAuth } from '../../context/AuthContext'
import { supabase } from '../../utils/supabase'
import { Users, CalendarCheck, Clock, Pill, TrendingUp, AlertCircle } from 'lucide-react'
import { format } from 'date-fns'
import { vi } from 'date-fns/locale'

export default function DashboardPage() {
  const { profile, isAdmin, isManager } = useAuth()
  const [stats, setStats] = useState({ nhanvien: 0, chamCongHomNay: 0, choXetDuyet: 0, thuocCanBo: 0 })
  const [loading, setLoading] = useState(true)

  const today = format(new Date(), "EEEE, dd MMMM yyyy", { locale: vi })

  useEffect(() => {
    fetchStats()
  }, [])

  async function fetchStats() {
    try {
      const todayStr = format(new Date(), 'yyyy-MM-dd')

      const [{ count: nhanvien }, { count: chamCong }, { count: choXet }] = await Promise.all([
        supabase.from('nhanvien').select('*', { count: 'exact', head: true }).eq('trang_thai', 'active'),
        supabase.from('chamcong').select('*', { count: 'exact', head: true }).eq('ngay', todayStr),
        supabase.from('donnghi').select('*', { count: 'exact', head: true }).eq('trang_thai', 'cho_duyet'),
      ])

      setStats({
        nhanvien: nhanvien || 0,
        chamCongHomNay: chamCong || 0,
        choXetDuyet: choXet || 0,
        thuocCanBo: 0,
      })
    } catch (err) {
      console.error('Lỗi load stats:', err)
    } finally {
      setLoading(false)
    }
  }

  const statCards = [
    {
      label: 'Tổng nhân viên',
      value: stats.nhanvien,
      icon: Users,
      color: 'bg-blue-50 text-blue-600',
      show: isManager,
    },
    {
      label: 'Chấm công hôm nay',
      value: stats.chamCongHomNay,
      icon: CalendarCheck,
      color: 'bg-emerald-50 text-emerald-600',
      show: true,
    },
    {
      label: 'Đơn chờ duyệt',
      value: stats.choXetDuyet,
      icon: Clock,
      color: 'bg-amber-50 text-amber-600',
      show: isManager,
    },
    {
      label: 'Thuốc sắp hết',
      value: stats.thuocCanBo,
      icon: Pill,
      color: 'bg-red-50 text-red-600',
      show: isManager,
    },
  ].filter(s => s.show)

  const quickActions = [
    { label: 'Chấm công ngay',     href: '/cham-cong',       color: 'bg-primary-600 text-white',   icon: CalendarCheck },
    { label: 'Đăng ký nghỉ phép',  href: '/nghi-phep',       color: 'bg-white border border-surface-200 text-surface-700', icon: Clock },
    { label: 'Mượn thuốc',         href: '/muon-thuoc',      color: 'bg-white border border-surface-200 text-surface-700', icon: Pill },
    { label: 'Xem lịch làm việc',  href: '/lich-lam-viec',   color: 'bg-white border border-surface-200 text-surface-700', icon: TrendingUp },
  ]

  return (
    <div className="space-y-6 animate-fade-in">
      {/* Greeting */}
      <div className="card p-6 bg-gradient-to-r from-primary-600 to-primary-700 border-0 text-white">
        <p className="text-primary-200 text-sm capitalize">{today}</p>
        <h1 className="text-2xl font-display font-bold mt-1">
          Xin chào, {profile?.ho_ten?.split(' ').pop() || 'bạn'} 👋
        </h1>
        <p className="text-primary-200 text-sm mt-1">
          {profile?.phongban?.ten || 'NhânSự Pro'} · {profile?.chucvu?.ten || ''}
        </p>
      </div>

      {/* Stat cards */}
      {loading ? (
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          {[1,2,3,4].map(i => (
            <div key={i} className="card p-5 animate-pulse">
              <div className="w-8 h-8 bg-surface-100 rounded-lg mb-3" />
              <div className="h-7 bg-surface-100 rounded w-12 mb-1.5" />
              <div className="h-3 bg-surface-100 rounded w-20" />
            </div>
          ))}
        </div>
      ) : (
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          {statCards.map(({ label, value, icon: Icon, color }) => (
            <div key={label} className="stat-card">
              <div className={`w-9 h-9 rounded-xl flex items-center justify-center ${color}`}>
                <Icon size={17} />
              </div>
              <div className="stat-value">{value}</div>
              <div className="stat-label">{label}</div>
            </div>
          ))}
        </div>
      )}

      {/* Quick actions */}
      <div>
        <h2 className="text-sm font-semibold text-surface-600 uppercase tracking-wide mb-3">Thao tác nhanh</h2>
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
          {quickActions.map(({ label, href, color, icon: Icon }) => (
            <a
              key={href}
              href={href}
              className={`flex items-center gap-3 p-4 rounded-2xl font-medium text-sm transition-all hover:shadow-card-hover hover:-translate-y-0.5 ${color}`}
            >
              <Icon size={16} />
              {label}
            </a>
          ))}
        </div>
      </div>

      {/* Notice nếu chưa có dữ liệu */}
      {!loading && stats.nhanvien === 0 && isAdmin && (
        <div className="card p-5 border-amber-100 bg-amber-50 flex gap-3">
          <AlertCircle size={18} className="text-amber-600 flex-shrink-0 mt-0.5" />
          <div>
            <p className="text-sm font-semibold text-amber-800">Hệ thống vừa được khởi tạo</p>
            <p className="text-xs text-amber-700 mt-1">
              Hãy vào <strong>Danh mục & Cấu hình</strong> để thêm phòng ban, chức vụ trước.
              Sau đó vào <strong>Quản lý tài khoản</strong> để thêm nhân viên.
            </p>
          </div>
        </div>
      )}
    </div>
  )
}
