import { FormEvent, useState } from 'react'
import { Navigate } from 'react-router-dom'
import { useAuth } from '../auth/AuthContext'
export default function Login() {
  const { signIn, profile } = useAuth()
  const [id, setId] = useState(''); const [pw, setPw] = useState(''); const [err, setErr] = useState<string | null>(null); const [busy, setBusy] = useState(false)
  if (profile) return <Navigate to={profile.role === 'admin' ? '/admin' : '/siswa'} replace />
  const submit = async (e: FormEvent) => { e.preventDefault(); setBusy(true); setErr(await signIn(id, pw)); setBusy(false) }
  return (
    <div className="min-h-screen grid place-items-center bg-navy p-4">
      <form onSubmit={submit} className="w-full max-w-sm bg-white rounded-xl p-6 space-y-4">
        <h1 className="text-2xl font-extrabold text-navy">Masuk ke Informatika Hub</h1>
        <p className="text-sm text-slate-600">Siswa memakai NIS. Guru memakai email.</p>
        <label className="block text-sm font-bold">NIS atau email
          <input className="mt-1 w-full border rounded px-3 py-2" value={id} onChange={e => setId(e.target.value)} required autoComplete="username" /></label>
        <label className="block text-sm font-bold">Kata sandi
          <input type="password" className="mt-1 w-full border rounded px-3 py-2" value={pw} onChange={e => setPw(e.target.value)} required autoComplete="current-password" /></label>
        {err && <p role="alert" className="text-sm text-red-600">{err}</p>}
        <button disabled={busy} className="w-full bg-electric text-white font-bold rounded py-2 disabled:opacity-60">{busy ? 'Memproses…' : 'Masuk'}</button>
      </form>
    </div>)
}
