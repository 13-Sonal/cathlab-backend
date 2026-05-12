import { useEffect, useState } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { videosApi } from '../api/endpoints'
import { Card, CardBody, CardHeader } from '../components/Card'
import { Button } from '../components/Button'
import { Badge } from '../components/Badge'
import { Spinner } from '../components/Spinner'
import { ArrowLeft, Download, Play, FileVideo, QrCode, Clock, HardDrive, Clapperboard } from 'lucide-react'

interface VideoDetail {
  id: string
  file_name: string
  status: string
  file_size: number
  format: string
  uploaded_at: string
  mp4_generated: boolean
  qr_code_png_base64?: string
  qr_code_data?: string
  access_url?: string
  patient?: { name: string; patient_id: string }
}

export function VideoDetailPage() {
  const { id } = useParams<{ id: string }>()
  const navigate = useNavigate()
  const [video, setVideo] = useState<VideoDetail | null>(null)
  const [loading, setLoading] = useState(true)
  const [mp4Loading, setMp4Loading] = useState(false)

  useEffect(() => {
    if (!id) return
    videosApi.get(id).then((res) => {
      setVideo(res.data.video ?? null)
    }).finally(() => setLoading(false))
  }, [id])

  const requestMp4 = async () => {
    if (!id) return
    setMp4Loading(true)
    try {
      await videosApi.requestMp4(id)
      alert('MP4 conversion started. Check back in a few minutes.')
    } finally {
      setMp4Loading(false)
    }
  }

  const statusVariant = (s: string) => {
    if (s === 'completed') return 'success'
    if (s === 'uploading') return 'info'
    if (s === 'failed') return 'error'
    return 'default'
  }

  const formatBytes = (b: number) => b > 1e6 ? `${(b / 1e6).toFixed(1)} MB` : `${Math.round(b / 1e3)} KB`

  if (loading) return <div className="flex justify-center py-20"><Spinner size="lg" /></div>
  if (!video) return <div className="text-center py-20 text-slate-500">Video not found</div>

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-3">
        <Button variant="ghost" size="sm" onClick={() => navigate(-1)}>
          <ArrowLeft className="w-4 h-4" /> Back
        </Button>
        <div className="flex-1">
          <h1 className="text-2xl font-semibold text-slate-800 truncate">{video.file_name}</h1>
          {video.patient && (
            <p className="text-sm text-slate-500">{video.patient.name} · {video.patient.patient_id}</p>
          )}
        </div>
        <Badge variant={statusVariant(video.status)}>{video.status}</Badge>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Player placeholder */}
        <div className="lg:col-span-2 space-y-4">
          <Card>
            <div className="aspect-video bg-slate-900 rounded-t-xl flex items-center justify-center">
              <div className="text-center">
                <div className="w-20 h-20 bg-white/10 rounded-full flex items-center justify-center mx-auto mb-4 backdrop-blur-sm">
                  <Play className="w-10 h-10 text-white ml-1" />
                </div>
                <p className="text-white text-sm">DICOM Video</p>
                <p className="text-white/50 text-xs mt-1">Streaming via session token</p>
              </div>
            </div>
            <CardBody className="flex gap-3">
              <Button variant="outline" size="sm">
                <Download className="w-4 h-4" /> Download DICOM
              </Button>
              {video.mp4_generated ? (
                <Button variant="outline" size="sm">
                  <Download className="w-4 h-4" /> Download MP4
                </Button>
              ) : (
                <Button variant="secondary" size="sm" loading={mp4Loading} onClick={requestMp4}>
                  <Clapperboard className="w-4 h-4" /> Convert to MP4
                </Button>
              )}
            </CardBody>
          </Card>
        </div>

        {/* Metadata + QR */}
        <div className="space-y-4">
          <Card>
            <CardHeader><h3 className="font-semibold text-slate-800">File Details</h3></CardHeader>
            <CardBody className="space-y-4">
              {[
                { icon: FileVideo, label: 'Format', value: video.format?.toUpperCase() ?? 'DICOM' },
                { icon: HardDrive, label: 'File Size', value: formatBytes(video.file_size) },
                { icon: Clock, label: 'Uploaded', value: video.uploaded_at ? new Date(video.uploaded_at).toLocaleString() : '—' },
              ].map(({ icon: Icon, label, value }) => (
                <div key={label} className="flex items-center gap-3">
                  <div className="p-2 bg-slate-100 rounded-lg">
                    <Icon className="w-4 h-4 text-slate-500" />
                  </div>
                  <div>
                    <p className="text-xs text-slate-500">{label}</p>
                    <p className="text-sm font-medium text-slate-800">{value}</p>
                  </div>
                </div>
              ))}
            </CardBody>
          </Card>

          {video.qr_code_png_base64 && (
            <Card>
              <CardHeader>
                <div className="flex items-center gap-2">
                  <QrCode className="w-4 h-4 text-slate-600" />
                  <h3 className="font-semibold text-slate-800">Patient Access QR</h3>
                </div>
              </CardHeader>
              <CardBody className="flex flex-col items-center gap-4">
                <div className="p-3 bg-white border border-slate-200 rounded-xl shadow-sm">
                  <img
                    src={`data:image/png;base64,${video.qr_code_png_base64}`}
                    alt="QR Code"
                    className="w-36 h-36"
                  />
                </div>
                {video.access_url && (
                  <Button variant="outline" size="sm" fullWidth onClick={() => navigator.clipboard.writeText(video.access_url ?? '')}>
                    Copy Access Link
                  </Button>
                )}
              </CardBody>
            </Card>
          )}
        </div>
      </div>
    </div>
  )
}
