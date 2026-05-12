import { useEffect, useState } from 'react'
import { videosApi } from '../api/endpoints'
import { Card } from '../components/Card'
import { Badge } from '../components/Badge'
import { Spinner } from '../components/Spinner'
import { Upload, Clock, Video } from 'lucide-react'

interface VideoRecord {
  id: string
  file_name: string
  status: string
  uploaded_at: string
  patient?: { name: string }
}

const ACTION_LABELS: Record<string, string> = {
  completed: 'Upload completed',
  uploading: 'Upload in progress',
  initiated: 'Upload initiated',
  failed: 'Upload failed',
}

export function ActivityPage() {
  const [videos, setVideos] = useState<VideoRecord[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    videosApi.list({ page: 1 }).then((res) => {
      setVideos(res.data.videos ?? [])
    }).finally(() => setLoading(false))
  }, [])

  const statusVariant = (s: string) => {
    if (s === 'completed') return 'success'
    if (s === 'uploading') return 'info'
    if (s === 'failed') return 'error'
    return 'default'
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold text-slate-800">Activity</h1>
        <p className="text-sm text-slate-500 mt-0.5">Recent video upload activity in your hospital</p>
      </div>

      <Card>
        {loading ? (
          <div className="py-16 flex justify-center"><Spinner /></div>
        ) : videos.length === 0 ? (
          <div className="py-16 text-center">
            <Video className="w-10 h-10 text-slate-200 mx-auto mb-3" />
            <p className="text-sm text-slate-400">No activity yet</p>
          </div>
        ) : (
          <div className="divide-y divide-slate-50">
            {videos.map((v) => (
              <div key={v.id} className="flex items-center gap-4 px-6 py-4 hover:bg-slate-50 transition-colors">
                <div className="p-2 bg-sky-50 rounded-lg">
                  <Upload className="w-4 h-4 text-sky-500" />
                </div>
                <div className="flex-1 min-w-0">
                  <p className="text-sm font-medium text-slate-800 truncate">
                    {ACTION_LABELS[v.status] ?? v.status} — <span className="font-normal text-slate-600">{v.file_name}</span>
                  </p>
                  {v.patient && (
                    <p className="text-xs text-slate-500 mt-0.5">Patient: {v.patient.name}</p>
                  )}
                </div>
                <Badge variant={statusVariant(v.status)}>{v.status}</Badge>
                <div className="flex items-center gap-1 text-xs text-slate-400 shrink-0">
                  <Clock className="w-3 h-3" />
                  {v.uploaded_at ? new Date(v.uploaded_at).toLocaleString() : '—'}
                </div>
              </div>
            ))}
          </div>
        )}
      </Card>
    </div>
  )
}
