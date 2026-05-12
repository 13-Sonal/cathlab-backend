import { useEffect, useState } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { patientsApi } from '../api/endpoints'
import { Card, CardBody, CardHeader } from '../components/Card'
import { Button } from '../components/Button'
import { Badge } from '../components/Badge'
import { Spinner } from '../components/Spinner'
import { ArrowLeft, User, Phone, Calendar, Video, Eye, QrCode, Clock } from 'lucide-react'

interface VideoRecord {
  video_id: string
  file_name: string
  status: string
  uploaded_at: string
  file_size_mb: number
  qr_code_data?: string
  access_url?: string
}

interface PatientRecord {
  id: string
  patient_id: string
  name: string
  phone: string
  date_of_birth?: string
  gender?: string
  email?: string
}

export function PatientDetailPage() {
  const { id } = useParams<{ id: string }>()
  const navigate = useNavigate()
  const [patient, setPatient] = useState<PatientRecord | null>(null)
  const [videos, setVideos] = useState<VideoRecord[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (!id) return
    patientsApi.get(id).then((pRes) => {
      setPatient(pRes.data.patient)
      setVideos(pRes.data.patient.videos ?? [])
    }).finally(() => setLoading(false))
  }, [id])

  const statusVariant = (s: string) => {
    if (s === 'completed') return 'success'
    if (s === 'uploading') return 'info'
    if (s === 'failed') return 'error'
    return 'default'
  }

  const formatMb = (mb: number) => `${mb.toFixed(1)} MB`

  if (loading) return <div className="flex justify-center py-20"><Spinner size="lg" /></div>
  if (!patient) return <div className="text-center py-20 text-slate-500">Patient not found</div>

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-3">
        <Button variant="ghost" size="sm" onClick={() => navigate('/patients')}>
          <ArrowLeft className="w-4 h-4" /> Back
        </Button>
        <div>
          <h1 className="text-2xl font-semibold text-slate-800">Patient Details</h1>
          <p className="text-sm text-slate-500">{patient.patient_id}</p>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Patient info */}
        <Card>
          <CardHeader><h2 className="font-semibold text-slate-800">Patient Information</h2></CardHeader>
          <CardBody className="space-y-4">
            {[
              { icon: User, label: 'Full Name', value: patient.name || '—' },
              { icon: Phone, label: 'Phone', value: patient.phone ? patient.phone.slice(0, 3) + '****' + patient.phone.slice(-3) : '—' },
              { icon: Calendar, label: 'Date of Birth', value: patient.date_of_birth || '—' },
              { icon: User, label: 'Gender', value: patient.gender || '—' },
            ].map(({ icon: Icon, label, value }) => (
              <div key={label} className="flex items-start gap-3">
                <div className="p-2 bg-slate-100 rounded-lg mt-0.5">
                  <Icon className="w-4 h-4 text-slate-500" />
                </div>
                <div>
                  <p className="text-xs text-slate-500">{label}</p>
                  <p className="text-sm font-medium text-slate-800 mt-0.5">{value}</p>
                </div>
              </div>
            ))}
          </CardBody>
        </Card>

        {/* Videos */}
        <div className="lg:col-span-2">
          <Card>
            <CardHeader>
              <div className="flex items-center justify-between">
                <h2 className="font-semibold text-slate-800">Videos ({videos.length})</h2>
                <Button size="sm" onClick={() => navigate('/upload')}>Upload New</Button>
              </div>
            </CardHeader>
            {videos.length === 0 ? (
              <div className="py-12 text-center">
                <Video className="w-10 h-10 text-slate-200 mx-auto mb-3" />
                <p className="text-sm text-slate-400">No videos yet</p>
              </div>
            ) : (
              <div className="divide-y divide-slate-50">
                {videos.map((v) => (
                  <div key={v.video_id} className="flex items-center gap-4 px-5 py-4 hover:bg-slate-50 transition-colors">
                    <div className="p-2 bg-slate-100 rounded-lg">
                      <Video className="w-4 h-4 text-slate-500" />
                    </div>
                    <div className="flex-1 min-w-0">
                      <p className="text-sm font-medium text-slate-800 truncate">{v.file_name}</p>
                      <div className="flex items-center gap-3 mt-1">
                        <span className="text-xs text-slate-400 flex items-center gap-1">
                          <Clock className="w-3 h-3" />
                          {v.uploaded_at ? new Date(v.uploaded_at).toLocaleDateString() : '—'}
                        </span>
                        <span className="text-xs text-slate-400">{formatMb(v.file_size_mb)}</span>
                      </div>
                    </div>
                    <Badge variant={statusVariant(v.status)}>{v.status}</Badge>
                    <div className="flex items-center gap-1">
                      {v.qr_code_data && (
                        <Button variant="ghost" size="sm" title="Copy access link" onClick={() => navigator.clipboard.writeText(v.access_url ?? v.qr_code_data ?? '')}>
                          <QrCode className="w-4 h-4" />
                        </Button>
                      )}
                      <Button variant="ghost" size="sm" onClick={() => navigate(`/video/${v.video_id}`)}>
                        <Eye className="w-4 h-4" />
                      </Button>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </Card>
        </div>
      </div>
    </div>
  )
}
