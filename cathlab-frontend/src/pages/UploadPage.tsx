import { useState, useRef } from 'react'
import { useNavigate } from 'react-router-dom'
import { videosApi, patientsApi } from '../api/endpoints'
import { Card, CardBody, CardHeader } from '../components/Card'
import { Button } from '../components/Button'
import { Input } from '../components/Input'
import { ArrowLeft, Upload, FileVideo, CheckCircle2, QrCode, X } from 'lucide-react'

const CHUNK_SIZE = 5 * 1024 * 1024 // 5 MB

type Step = 'form' | 'uploading' | 'success'

interface UploadResult {
  video_id: string
  qr_code_png_base64?: string
  qr_code_data?: string
  access_url?: string
}

export function UploadPage() {
  const navigate = useNavigate()
  const fileRef = useRef<HTMLInputElement>(null)
  const [file, setFile] = useState<File | null>(null)
  const [patientSearch, setPatientSearch] = useState('')
  const [patientId, setPatientId] = useState('')
  const [patientName, setPatientName] = useState('')
  const [patientSuggestions, setPatientSuggestions] = useState<{ id: string; patient_id: string; name: string }[]>([])
  const [step, setStep] = useState<Step>('form')
  const [progress, setProgress] = useState(0)
  const [result, setResult] = useState<UploadResult | null>(null)
  const [error, setError] = useState('')

  const searchPatients = async (q: string) => {
    setPatientSearch(q)
    if (q.length < 2) { setPatientSuggestions([]); return }
    const res = await patientsApi.list({ search: q })
    setPatientSuggestions((res.data.patients ?? []).slice(0, 5))
  }

  const selectPatient = (p: { id: string; patient_id: string; name: string }) => {
    setPatientId(p.id)
    setPatientName(p.name)
    setPatientSearch(p.name || p.patient_id)
    setPatientSuggestions([])
  }

  const handleUpload = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!file || !patientId) return
    setError('')
    setStep('uploading')
    setProgress(0)

    try {
      // 1. Initiate upload
      const initRes = await videosApi.initiateUpload({
        patient_id: patientId,
        file_name: file.name,
        file_size: file.size,
      })
      const { video_id, upload_id, presigned_urls } = initRes.data

      // 2. Upload each part directly to S3
      const totalParts = presigned_urls.length
      const etags: { part_number: number; etag: string }[] = []

      for (let i = 0; i < totalParts; i++) {
        const start = i * CHUNK_SIZE
        const chunk = file.slice(start, start + CHUNK_SIZE)
        const res = await fetch(presigned_urls[i].url, { method: 'PUT', body: chunk })
        const etag = res.headers.get('ETag') ?? ''
        etags.push({ part_number: presigned_urls[i].part_number, etag })
        setProgress(Math.round(((i + 1) / totalParts) * 100))
      }

      // 3. Complete upload
      const completeRes = await videosApi.completeUpload(video_id, upload_id, etags)
      setResult(completeRes.data)
      setStep('success')
    } catch (err: unknown) {
      const msg = (err as { response?: { data?: { message?: string } } })?.response?.data?.message
      setError(msg || 'Upload failed. Please try again.')
      setStep('form')
    }
  }

  if (step === 'uploading') return (
    <div className="max-w-lg mx-auto">
      <Card>
        <CardBody className="text-center py-12">
          <div className="w-16 h-16 bg-sky-100 rounded-full flex items-center justify-center mx-auto mb-4">
            <Upload className="w-8 h-8 text-sky-500 animate-pulse" />
          </div>
          <h2 className="font-semibold text-slate-800 text-lg mb-2">Uploading to S3…</h2>
          <p className="text-sm text-slate-500 mb-6">Please keep this page open</p>
          <div className="w-full bg-slate-100 rounded-full h-2 mb-2">
            <div className="bg-sky-500 h-2 rounded-full transition-all duration-300" style={{ width: `${progress}%` }} />
          </div>
          <p className="text-xs text-slate-500">{progress}% complete</p>
        </CardBody>
      </Card>
    </div>
  )

  if (step === 'success' && result) return (
    <div className="max-w-lg mx-auto">
      <Card>
        <CardBody className="text-center py-8">
          <div className="w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
            <CheckCircle2 className="w-8 h-8 text-green-500" />
          </div>
          <h2 className="font-semibold text-slate-800 text-lg mb-1">Upload Successful!</h2>
          <p className="text-sm text-slate-500 mb-6">QR code generated for patient access</p>

          {result.qr_code_png_base64 && (
            <div className="flex justify-center mb-6">
              <div className="p-4 bg-white border border-slate-200 rounded-xl inline-block shadow-sm">
                <img
                  src={`data:image/png;base64,${result.qr_code_png_base64}`}
                  alt="QR Code"
                  className="w-40 h-40"
                />
              </div>
            </div>
          )}

          {result.access_url && (
            <div className="flex items-center gap-2 bg-slate-50 border border-slate-200 rounded-lg px-4 py-3 mb-6 text-left">
              <QrCode className="w-4 h-4 text-slate-400 shrink-0" />
              <p className="text-xs text-slate-600 break-all flex-1">{result.access_url}</p>
              <Button variant="ghost" size="sm" onClick={() => navigator.clipboard.writeText(result.access_url ?? '')}>
                Copy
              </Button>
            </div>
          )}

          <div className="flex gap-3">
            <Button variant="outline" fullWidth onClick={() => navigate(`/video/${result.video_id}`)}>
              View Video
            </Button>
            <Button fullWidth onClick={() => { setStep('form'); setFile(null); setResult(null) }}>
              Upload Another
            </Button>
          </div>
        </CardBody>
      </Card>
    </div>
  )

  return (
    <div className="max-w-2xl mx-auto space-y-6">
      <div className="flex items-center gap-3">
        <Button variant="ghost" size="sm" onClick={() => navigate(-1)}>
          <ArrowLeft className="w-4 h-4" /> Back
        </Button>
        <h1 className="text-2xl font-semibold text-slate-800">Upload DICOM Video</h1>
      </div>

      <Card>
        <CardHeader><h2 className="font-semibold text-slate-700">Upload Details</h2></CardHeader>
        <CardBody>
          <form onSubmit={handleUpload} className="space-y-5">
            {/* Patient search */}
            <div className="relative">
              <Input
                label="Patient"
                placeholder="Search by name or patient ID…"
                value={patientSearch}
                onChange={(e) => searchPatients(e.target.value)}
                required
              />
              {patientSuggestions.length > 0 && (
                <div className="absolute z-10 w-full mt-1 bg-white border border-slate-200 rounded-lg shadow-lg overflow-hidden">
                  {patientSuggestions.map((p) => (
                    <button
                      key={p.id}
                      type="button"
                      className="w-full px-4 py-3 text-left hover:bg-slate-50 transition-colors text-sm"
                      onClick={() => selectPatient(p)}
                    >
                      <span className="font-medium text-slate-800">{p.name || '—'}</span>
                      <span className="text-slate-400 ml-2">{p.patient_id}</span>
                    </button>
                  ))}
                </div>
              )}
              {patientName && (
                <div className="mt-2 flex items-center gap-2 text-sm text-green-600">
                  <CheckCircle2 className="w-4 h-4" />
                  Selected: <strong>{patientName}</strong>
                  <button type="button" onClick={() => { setPatientId(''); setPatientName(''); setPatientSearch('') }}>
                    <X className="w-3.5 h-3.5 text-slate-400 hover:text-slate-600" />
                  </button>
                </div>
              )}
            </div>

            {/* File drop zone */}
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1.5">DICOM File (.dcm)</label>
              <div
                className="border-2 border-dashed border-slate-200 rounded-xl p-8 text-center cursor-pointer hover:border-sky-400 hover:bg-sky-50 transition-colors"
                onClick={() => fileRef.current?.click()}
              >
                {file ? (
                  <div className="flex items-center justify-center gap-3">
                    <FileVideo className="w-8 h-8 text-sky-500" />
                    <div className="text-left">
                      <p className="text-sm font-medium text-slate-800">{file.name}</p>
                      <p className="text-xs text-slate-500">{(file.size / 1e6).toFixed(1)} MB</p>
                    </div>
                    <button type="button" onClick={(e) => { e.stopPropagation(); setFile(null) }}>
                      <X className="w-5 h-5 text-slate-400 hover:text-slate-600" />
                    </button>
                  </div>
                ) : (
                  <>
                    <Upload className="w-10 h-10 text-slate-300 mx-auto mb-3" />
                    <p className="text-sm text-slate-500">Click to select a DICOM file</p>
                    <p className="text-xs text-slate-400 mt-1">Only .dcm files · Max 1 GB</p>
                  </>
                )}
                <input
                  ref={fileRef}
                  type="file"
                  accept=".dcm"
                  className="hidden"
                  onChange={(e) => setFile(e.target.files?.[0] ?? null)}
                />
              </div>
            </div>

            {error && (
              <div className="px-4 py-3 bg-red-50 border border-red-200 rounded-lg text-sm text-red-600">{error}</div>
            )}

            <Button type="submit" fullWidth size="lg" disabled={!file || !patientId}>
              <Upload className="w-4 h-4" /> Start Upload
            </Button>
          </form>
        </CardBody>
      </Card>
    </div>
  )
}
