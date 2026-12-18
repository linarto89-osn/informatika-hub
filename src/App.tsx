import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import { AuthProvider } from './auth/AuthContext'
import Guard from './components/Guard'
import Shell, { NavItem } from './components/Shell'
import Login from './pages/Login'
import Placeholder from './pages/Placeholder'
const admin: NavItem[] = [['', 'Dashboard'], ['siswa', 'Data Siswa'], ['kelas', 'Data Kelas'], ['materi', 'Materi Pembelajaran'], ['bank-soal', 'Bank Soal'], ['ujian', 'Manajemen Ujian'], ['hasil', 'Hasil Ujian'], ['nilai', 'Rekap Nilai'], ['monitoring', 'Monitoring Aktivitas'], ['penghargaan', 'Penghargaan'], ['pengumuman', 'Pengumuman'], ['pengaturan', 'Pengaturan']].map(([to, label]) => ({ to, label }))
const siswa: NavItem[] = [['', 'Dashboard'], ['materi', 'Materi Pembelajaran'], ['latihan', 'Latihan Soal'], ['ujian', 'Ujian Online'], ['progress', 'Progress Belajar'], ['penghargaan', 'Koleksi Penghargaan'], ['peringkat', 'Peringkat Kelas'], ['riwayat', 'Riwayat Aktivitas'], ['profil', 'Profil Saya']].map(([to, label]) => ({ to, label }))
const pages = (items: NavItem[]) => items.map(i => <Route key={i.to} path={i.to || undefined} index={!i.to} element={<Placeholder title={i.label} />} />)
export default function App() {
  return (
    <AuthProvider><BrowserRouter><Routes>
      <Route path="/login" element={<Login />} />
      <Route element={<Guard role="admin" />}><Route path="/admin" element={<Shell items={admin} base="/admin" />}>{pages(admin)}</Route></Route>
      <Route element={<Guard role="siswa" />}><Route path="/siswa" element={<Shell items={siswa} base="/siswa" />}>{pages(siswa)}</Route></Route>
      <Route path="*" element={<Navigate to="/login" replace />} />
    </Routes></BrowserRouter></AuthProvider>)
}
