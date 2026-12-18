# Informatika Learning Hub – SMA Negeri 1 Jepon (Tahap 1: Fondasi)

## Isi tahap ini
Proyek React+Vite+TS+Tailwind, `netlify.toml`, skema 22 tabel, RLS, login (NIS/email), pemisahan Admin/Siswa, fungsi server untuk progres membaca dan simpan jawaban, Edge Function pembuat akun siswa.

## 1. Supabase
1. Buat proyek di supabase.com.
2. SQL Editor → tempel isi `supabase/schema.sql` → Run.
3. Storage → buat bucket privat `materials`, lalu aktifkan 2 policy yang dikomentari di akhir schema.
4. Authentication → Providers → Email: matikan "Confirm email" dan matikan "Allow new users to sign up" (akun hanya dibuat admin).
5. Deploy fungsi: `npx supabase functions deploy create-students`.

## 2. Akun admin (aman)
1. Authentication → Users → Add user (email guru + password, centang Auto Confirm).
2. SQL Editor: `update profiles set role='admin', full_name='Nama Guru' where id=(select id from auth.users where email='guru@email.com');`
Siswa tidak bisa melakukan ini: trigger `protect_profile` dan RLS menolak perubahan peran.

## 3. Jalankan lokal
`cp .env.example .env` → isi URL dan anon key → `npm install` → `npm run dev`

## 4. Deploy Netlify
Push ke GitHub → app.netlify.com → Add new site → Import from Git. Build `npm run build`, publish `dist` (sudah di netlify.toml). Site configuration → Environment variables: isi `VITE_SUPABASE_URL` dan `VITE_SUPABASE_ANON_KEY`. Jangan pernah isi service role key di Netlify.

## Belum dibangun (tahap berikutnya)
Dashboard + grafik, CRUD materi + editor + upload, pembaca materi dengan tracking, bank soal, ujian siswa (timer, autosave, submit), rekap nilai + Excel/CSV/PDF, gamifikasi, impor siswa via Excel, data demo.
