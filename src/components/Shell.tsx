import { NavLink, Outlet } from 'react-router-dom'
import { Menu } from 'lucide-react'
import { useState } from 'react'
import { useAuth } from '../auth/AuthContext'
export type NavItem = { to: string; label: string }
export default function Shell({ items, base }: { items: NavItem[]; base: string }) {
  const { profile, signOut } = useAuth(); const [open, setOpen] = useState(false)
  return (
    <div className="min-h-screen md:flex">
      <aside className={`${open ? 'block' : 'hidden'} md:block w-full md:w-64 bg-navy text-white p-4 shrink-0`}>
        <p className="font-extrabold text-lg mb-1">Informatika Hub</p>
        <p className="text-cyan text-sm mb-6">SMA Negeri 1 Jepon</p>
        <nav className="space-y-1">{items.map(i => (
          <NavLink key={i.to} to={`${base}/${i.to}`.replace(/\/$/, '')} end={i.to === ''} onClick={() => setOpen(false)}
            className={({ isActive }) => `block rounded px-3 py-2 text-sm focus-visible:outline focus-visible:outline-2 focus-visible:outline-cyan ${isActive ? 'bg-electric font-bold' : 'hover:bg-white/10'}`}>{i.label}</NavLink>))}
        </nav>
      </aside>
      <div className="flex-1 min-w-0">
        <header className="flex items-center justify-between bg-white border-b px-4 py-3">
          <button className="md:hidden" aria-label="Menu" onClick={() => setOpen(!open)}><Menu /></button>
          <span className="text-sm">{profile?.full_name}</span>
          <button onClick={signOut} className="text-sm text-electric font-bold">Keluar</button>
        </header>
        <main className="p-4 md:p-8"><Outlet /></main>
      </div>
    </div>)
}
