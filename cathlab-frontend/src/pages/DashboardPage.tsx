import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { videosApi, patientsApi } from '../api/endpoints'
import { Card, CardBody, CardHeader } from '../components/Card'
import { Button } from '../components/Button'
import { Badge } from '../components/Badge'
import { Spinner } from '../components/Spinner'
import { useAuthStore } from '../store/authStore'
import { Upload, Video, Users, TrendingUp, Building2, Eye, Clock } from 'lucide-react'

interface VideoRecord {
  id: string
  file_name: string
  status: string
  uploaded_at: string
  patient?: { name: string }
}

export function DashboardPage() {
  const navigate = useNavigate()
  const { user } = useAuthStore()
  const [videos, setVideos] = useState<VideoRecord[]>([])
  const [patientCount, setPatientCount] = useState(0)
  const [videoCount, setVideoCount] = useState(0)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    Promise.all([
      videosApi.list({ page: 1 }),
      patientsApi.list({ page: 1 }),
    ]).then(([vRes, pRes]) => {
      setVideos(vRes.data.videos?.slice(0, 5) ?? [])
      setVideoCount(vRes.data.meta?.total_count ?? vRes.data.videos?.length ?? 0)
      setPatientCount(pRes.data.meta?.total_count ?? pRes.data.patients?.length ?? 0)
    }).finally(() => setLoading(false))
  }, [])

  const statusVariant = (s: string) => {
    if (s === 'completed') return 'success'
    if (s === 'uploading') return 'info'
    if (s === 'failed') return 'error'
    return 'default'
  }

  if (loading) return (
    <div className="flex justify-center py-20"><Spinner size="lg" /></div>
  )

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-semibold text-slate-800">Dashboard</h1>
          <p className="text-sm text-slate-500 mt-0.5">Welcome back, {user?.name}</p>
        </div>
        <Button onClick={() => navigate('/upload')}>
          <Upload className="w-4 h-4" /> Upload Video
        </Button>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        {[
          { label: 'Total Videos', value: videoCount, icon: Video, color: 'text-sky-600 bg-sky-50' },
          { label: 'Total Patients', value: patientCount, icon: Users, color: 'text-teal-600 bg-teal-50' },
          { label: 'Hospital', value: user?.current_hospital?.name ?? '—', icon: Building2, color: 'text-purple-600 bg-purple-50', small: true },
          { label: 'Role', value: user?.role ?? '—', icon: TrendingUp, color: 'text-orange-600 bg-orange-50', small: true },
        ].map((s) => (
          <Card key={s.label}>
            <CardBody className="flex items-center gap-4 p-5">
              <div className={`p-3 rounded-xl ${s.color}`}>
                <s.icon className="w-5 h-5" />
              </div>
              <div>
                <p className="text-xs text-slate-500">{s.label}</p>
                <p className={`font-semibold text-slate-800 mt-0.5 ${s.small ? 'text-sm' : 'text-2xl'}`}>{s.value}</p>
              </div>
            </CardBody>
          </Card>
        ))}
      </div>

      {/* Recent videos */}
      <Card>
        <CardHeader>
          <div className="flex items-center justify-between">
            <h2 className="font-semibold text-slate-800">Recent Videos</h2>
            <Button variant="ghost" size="sm" onClick={() => navigate('/patients')}>View all</Button>
          </div>
        </CardHeader>
        <div className="divide-y divide-slate-100">
          {videos.length === 0 && (
            <div className="py-12 text-center text-slate-400 text-sm">No videos uploaded yet</div>
          )}
          {videos.map((v) => (
            <div key={v.id} className="flex items-center gap-4 px-6 py-4 hover:bg-slate-50 transition-colors">
              <div className="p-2 bg-slate-100 rounded-lg">
                <Video className="w-4 h-4 text-slate-500" />
              </div>
              <div className="flex-1 min-w-0">
                <p className="text-sm font-medium text-slate-800 truncate">{v.file_name}</p>
                {v.patient && <p className="text-xs text-slate-500">{v.patient.name}</p>}
              </div>
              <Badge variant={statusVariant(v.status)}>{v.status}</Badge>
              <div className="flex items-center gap-1 text-xs text-slate-400">
                <Clock className="w-3 h-3" />
                {v.uploaded_at ? new Date(v.uploaded_at).toLocaleDateString() : '—'}
              </div>
              <Button variant="ghost" size="sm" onClick={() => navigate(`/video/${v.id}`)}>
                <Eye className="w-4 h-4" />
              </Button>
            </div>
          ))}
        </div>
      </Card>
    </div>
  )
}
