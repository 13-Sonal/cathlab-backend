import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import { useAuthStore } from './store/authStore'
import { Layout } from './components/Layout'
import { LoginPage } from './pages/LoginPage'
import { DashboardPage } from './pages/DashboardPage'
import { PatientsPage } from './pages/PatientsPage'
import { PatientDetailPage } from './pages/PatientDetailPage'
import { UploadPage } from './pages/UploadPage'
import { VideoDetailPage } from './pages/VideoDetailPage'
import { HospitalsPage } from './pages/HospitalsPage'
import { ActivityPage } from './pages/ActivityPage'
import { PatientAccessPage } from './pages/PatientAccessPage'

function RequireAuth({ children }: { children: React.ReactNode }) {
  const { token } = useAuthStore()
  if (!token) return <Navigate to="/" replace />
  return <Layout>{children}</Layout>
}

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<LoginPage />} />
        <Route path="/access/:code" element={<PatientAccessPage />} />
        <Route path="/access" element={<PatientAccessPage />} />
        <Route path="/dashboard" element={<RequireAuth><DashboardPage /></RequireAuth>} />
        <Route path="/patients" element={<RequireAuth><PatientsPage /></RequireAuth>} />
        <Route path="/patients/:id" element={<RequireAuth><PatientDetailPage /></RequireAuth>} />
        <Route path="/upload" element={<RequireAuth><UploadPage /></RequireAuth>} />
        <Route path="/video/:id" element={<RequireAuth><VideoDetailPage /></RequireAuth>} />
        <Route path="/hospitals" element={<RequireAuth><HospitalsPage /></RequireAuth>} />
        <Route path="/activity" element={<RequireAuth><ActivityPage /></RequireAuth>} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </BrowserRouter>
  )
}
