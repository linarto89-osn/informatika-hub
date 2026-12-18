import { Navigate, Outlet } from 'react-router-dom'
import { useAuth } from '../auth/AuthContext'
// Guard hanya untuk UX. Keamanan sebenarnya ada di RLS database.
export default function Guard({ role }: { role: 'admin' | 'siswa' }) {
  const { session, profile, loading } = useAuth()
  if (loading) return <p className="p-8">Memuat…</p>
  if (!session || !profile || !profile.is_active) return <Navigate to="/login" replace />
  if (profile.role !== role) return <Navigate to={profile.role === 'admin' ? '/admin' : '/siswa'} replace />
  return <Outlet />
}
