import { createContext, useContext, useEffect, useState, ReactNode } from 'react'
import type { Session } from '@supabase/supabase-js'
import { supabase, nisToEmail } from '../lib/supabase'
export type Profile = { id: string; full_name: string; role: 'admin' | 'siswa'; class_id: string | null; is_active: boolean }
type Ctx = { session: Session | null; profile: Profile | null; loading: boolean
  signIn: (id: string, password: string) => Promise<string | null>; signOut: () => Promise<void> }
const C = createContext<Ctx>(null!)
export const useAuth = () => useContext(C)
export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null)
  const [profile, setProfile] = useState<Profile | null>(null)
  const [loading, setLoading] = useState(true)
  const load = async (s: Session | null) => {
    setSession(s)
    if (!s) { setProfile(null); setLoading(false); return }
    const { data } = await supabase.from('profiles').select('*').eq('id', s.user.id).single()
    setProfile(data as Profile | null); setLoading(false)
  }
  useEffect(() => {
    supabase.auth.getSession().then(({ data }) => load(data.session))
    const { data: sub } = supabase.auth.onAuthStateChange((_e, s) => { load(s) })
    return () => sub.subscription.unsubscribe()
  }, [])
  const signIn = async (id: string, password: string) => {
    const email = id.includes('@') ? id : nisToEmail(id)
    const { error } = await supabase.auth.signInWithPassword({ email, password })
    return error ? 'NIS/username atau kata sandi salah.' : null
  }
  const signOut = async () => { await supabase.auth.signOut() }
  return <C.Provider value={{ session, profile, loading, signIn, signOut }}>{children}</C.Provider>
}
