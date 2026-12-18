import { createClient } from '@supabase/supabase-js'
export const supabase = createClient(import.meta.env.VITE_SUPABASE_URL, import.meta.env.VITE_SUPABASE_ANON_KEY)
// Siswa login memakai NIS; Supabase Auth membutuhkan email, jadi NIS dipetakan ke email internal.
export const nisToEmail = (nis: string) => `${nis.trim().toLowerCase()}@siswa.sman1jepon.id`
