import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { patientsApi } from '../api/endpoints'
import { Card } from '../components/Card'
import { Button } from '../components/Button'
import { Input } from '../components/Input'
import { Badge } from '../components/Badge'
import { Spinner } from '../components/Spinner'
import { Search, Users, Eye, Video, Upload, ChevronLeft, ChevronRight } from 'lucide-react'

interface Patient {
  id: string
  patient_id: string
  name: string
  phone: string
  videos_count?: number
}

export function PatientsPage() {
  const navigate = useNavigate()
  const [patients, setPatients] = useState<Patient[]>([])
  const [search, setSearch] = useState('')
  const [page, setPage] = useState(1)
  const [totalPages, setTotalPages] = useState(1)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    setLoading(true)
    patientsApi.list({ search: search || undefined, page }).then((res) => {
      setPatients(res.data.patients ?? [])
      setTotalPages(res.data.meta?.total_pages ?? 1)
    }).finally(() => setLoading(false))
  }, [search, page])

  const maskedPhone = (phone: string) =>
    phone ? phone.slice(0, 3) + '****' + phone.slice(-3) : '—'

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-semibold text-slate-800">Patients</h1>
          <p className="text-sm text-slate-500 mt-0.5">Manage patient records and videos</p>
        </div>
        <Button onClick={() => navigate('/upload')}>
          <Upload className="w-4 h-4" /> Upload Video
        </Button>
      </div>

      <Card>
        <div className="p-4 border-b border-slate-100">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" />
            <Input
              className="pl-9"
              placeholder="Search by name, patient ID or phone..."
              value={search}
              onChange={(e) => { setSearch(e.target.value); setPage(1) }}
            />
          </div>
        </div>

        {loading ? (
          <div className="py-16 flex justify-center"><Spinner /></div>
        ) : patients.length === 0 ? (
          <div className="py-16 text-center">
            <Users className="w-10 h-10 text-slate-300 mx-auto mb-3" />
            <p className="text-slate-500 text-sm">No patients found</p>
          </div>
        ) : (
          <>
            <table className="w-full">
              <thead className="bg-slate-50 border-b border-slate-100">
                <tr>
                  {['Patient ID', 'Name', 'Phone', 'Videos', 'Actions'].map((h) => (
                    <th key={h} className="px-5 py-3 text-left text-xs font-semibold text-slate-500 uppercase tracking-wide">{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-50">
                {patients.map((p) => (
                  <tr key={p.id} className="hover:bg-slate-50 transition-colors">
                    <td className="px-5 py-4">
                      <Badge variant="default">{p.patient_id}</Badge>
                    </td>
                    <td className="px-5 py-4 text-sm font-medium text-slate-800">{p.name || '—'}</td>
                    <td className="px-5 py-4 text-sm text-slate-600">{maskedPhone(p.phone)}</td>
                    <td className="px-5 py-4">
                      <div className="flex items-center gap-1 text-sm text-slate-600">
                        <Video className="w-3.5 h-3.5" />
                        {p.videos_count ?? 0}
                      </div>
                    </td>
                    <td className="px-5 py-4">
                      <Button variant="ghost" size="sm" onClick={() => navigate(`/patients/${p.id}`)}>
                        <Eye className="w-4 h-4" /> View
                      </Button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>

            {totalPages > 1 && (
              <div className="flex items-center justify-between px-5 py-4 border-t border-slate-100">
                <p className="text-xs text-slate-500">Page {page} of {totalPages}</p>
                <div className="flex gap-2">
                  <Button variant="outline" size="sm" disabled={page === 1} onClick={() => setPage(p => p - 1)}>
                    <ChevronLeft className="w-4 h-4" />
                  </Button>
                  <Button variant="outline" size="sm" disabled={page === totalPages} onClick={() => setPage(p => p + 1)}>
                    <ChevronRight className="w-4 h-4" />
                  </Button>
                </div>
              </div>
            )}
          </>
        )}
      </Card>
    </div>
  )
}
