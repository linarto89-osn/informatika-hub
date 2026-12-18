// Edge Function: admin membuat/mengimpor akun siswa. Service role key hanya ada di server (otomatis tersedia di Supabase).
import { createClient } from 'npm:@supabase/supabase-js@2'
const cors = { 'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Headers': 'authorization, content-type' }
Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors })
  const url = Deno.env.get('SUPABASE_URL')!
  const caller = createClient(url, Deno.env.get('SUPABASE_ANON_KEY')!, { global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } } })
  const { data: { user } } = await caller.auth.getUser()
  const { data: me } = user ? await caller.from('profiles').select('role,is_active').eq('id', user.id).single() : { data: null }
  if (me?.role !== 'admin' || !me.is_active) return new Response('Forbidden', { status: 403, headers: cors })
  const admin = createClient(url, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!)
  const rows: { nis: string; full_name: string; class_id: string; password: string; nisn?: string; gender?: string }[] = (await req.json()).students
  const result = []
  for (const r of rows) {
    const { data, error } = await admin.auth.admin.createUser({ email: `${r.nis.toLowerCase()}@siswa.sman1jepon.id`, password: r.password, email_confirm: true, user_metadata: { full_name: r.full_name } })
    if (error || !data.user) { result.push({ nis: r.nis, ok: false, error: error?.message }); continue }
    await admin.from('profiles').update({ class_id: r.class_id }).eq('id', data.user.id)
    await admin.from('students').insert({ id: data.user.id, nis: r.nis, nisn: r.nisn, gender: r.gender, username: r.nis })
    result.push({ nis: r.nis, ok: true })
  }
  return new Response(JSON.stringify(result), { headers: { ...cors, 'Content-Type': 'application/json' } })
})
