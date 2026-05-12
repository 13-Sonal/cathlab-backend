import { BrowserRouter, Routes, Route, Navigate } from 'react-router';
import { LoginPage } from './pages/LoginPage';
import { DashboardPage } from './pages/DashboardPage';
import { UploadPage } from './pages/UploadPage';
import { PatientsPage } from './pages/PatientsPage';
import { PatientDetailPage } from './pages/PatientDetailPage';
import { VideoPlayerPage } from './pages/VideoPlayerPage';
import { PatientAccessPage } from './pages/PatientAccessPage';
import { HospitalsPage } from './pages/HospitalsPage';
import { ActivityPage } from './pages/ActivityPage';
import { Layout } from './components/Layout';

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<LoginPage />} />
        <Route path="/patient-access" element={<PatientAccessPage />} />

        <Route path="/dashboard" element={<Layout><DashboardPage /></Layout>} />
        <Route path="/upload" element={<Layout><UploadPage /></Layout>} />
        <Route path="/patients" element={<Layout><PatientsPage /></Layout>} />
        <Route path="/patients/:id" element={<Layout><PatientDetailPage /></Layout>} />
        <Route path="/video/:id" element={<Layout><VideoPlayerPage /></Layout>} />
        <Route path="/hospitals" element={<Layout><HospitalsPage /></Layout>} />
        <Route path="/activity" element={<Layout><ActivityPage /></Layout>} />

        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </BrowserRouter>
  );
}