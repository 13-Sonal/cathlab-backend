import { useState } from 'react'
import { useParams } from 'react-router-dom'
import { publicApi } from '../api/endpoints'
import { Card, CardBody } from '../components/Card'
import { Button } from '../components/Button'
import { Input } from '../components/Input'
import { Shield, Download, Video, CheckCircle2 } from 'lucide-react'

type Step = 'send' | 'otp' | 'access'

export function PatientAccessPage() {
  const { code: urlCode } = useParams<{ code?: string }>()
  const [code, setCode] = useState(urlCode ?? '')
  const [phoneMasked, setPhoneMasked] = useState('')
  const [otp, setOtp] = useState('')
  const [dicomUrl, setDicomUrl] = useState('')
  const [mp4Url, setMp4Url] = useState('')
  const [step, setStep] = useState<Step>('send')
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)

  const handleRequestOtp = async (e: React.FormEvent) => {
    e.preventDefault()
    setError('')
    setLoading(true)
    try {
      const res = await publicApi.requestAccess(code)
      setPhoneMasked(res.data.phone_masked ?? '')
      setStep('otp')
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message || 'Invalid access code')
    } finally {
      setLoading(false)
    }
  }

  const handleVerifyOtp = async (e: React.FormEvent) => {
    e.preventDefault()
    setError('')
    setLoading(true)
    try {
      const res = await publicApi.verifyOtp(code, otp)
      const { session_token, video_id } = res.data
      const [dRes, mRes] = await Promise.allSettled([
        publicApi.downloadDicom(video_id, session_token),
        publicApi.downloadMp4(video_id, session_token),
      ])
      if (dRes.status === 'fulfilled') setDicomUrl(dRes.value.data.download_url ?? '')
      if (mRes.status === 'fulfilled') setMp4Url(mRes.value.data.download_url ?? '')
      setStep('access')
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message || 'Invalid or expired OTP')
    } finally {
      setLoading(false)
    }
  }

  const bg = 'min-h-screen flex items-center justify-center bg-gradient-to-br from-sky-50 to-teal-50 p-4'

  if (step === 'send') return (
    <div className={bg}>
      <Card className="w-full max-w-md">
        <CardBody>
          <div className="text-center mb-8">
            <div className="inline-flex items-center justify-center w-14 h-14 bg-sky-100 rounded-2xl mb-4">
              <Shield className="w-7 h-7 text-sky-500" />
            </div>
            <h1 className="text-xl font-semibold text-slate-800">Patient Access Portal</h1>
            <p className="text-sm text-slate-500 mt-1">An OTP will be sent to your registered phone</p>
          </div>
          <form onSubmit={handleRequestOtp} className="space-y-4">
            <Input
              label="Access Code"
              placeholder="Enter your access code"
              value={code}
              onChange={e => setCode(e.target.value)}
              required
              readOnly={!!urlCode}
            />
            {error && <div className="px-3 py-2 bg-red-50 border border-red-200 rounded-lg text-sm text-red-600">{error}</div>}
            <Button type="submit" fullWidth size="lg" loading={loading}>Send OTP</Button>
          </form>
        </CardBody>
      </Card>
    </div>
  )

  if (step === 'otp') return (
    <div className={bg}>
      <Card className="w-full max-w-md">
        <CardBody>
          <div className="text-center mb-8">
            <div className="inline-flex items-center justify-center w-14 h-14 bg-teal-100 rounded-2xl mb-4">
              <Shield className="w-7 h-7 text-teal-500" />
            </div>
            <h1 className="text-xl font-semibold text-slate-800">Verify OTP</h1>
            <p className="text-sm text-slate-500 mt-1">
              {phoneMasked ? `OTP sent to ${phoneMasked}` : 'Enter the OTP sent to your registered phone'}
            </p>
          </div>
          <form onSubmit={handleVerifyOtp} className="space-y-4">
            <Input label="OTP Code" placeholder="6-digit code" maxLength={6} value={otp} onChange={e => setOtp(e.target.value)} required />
            {error && <div className="px-3 py-2 bg-red-50 border border-red-200 rounded-lg text-sm text-red-600">{error}</div>}
            <Button type="submit" fullWidth size="lg" loading={loading}>Verify</Button>
            <Button type="button" variant="ghost" fullWidth onClick={() => setStep('send')}>← Back</Button>
          </form>
        </CardBody>
      </Card>
    </div>
  )

  return (
    <div className={bg}>
      <Card className="w-full max-w-md">
        <CardBody>
          <div className="text-center mb-8">
            <div className="inline-flex items-center justify-center w-14 h-14 bg-green-100 rounded-2xl mb-4">
              <CheckCircle2 className="w-7 h-7 text-green-500" />
            </div>
            <h1 className="text-xl font-semibold text-slate-800">Access Granted</h1>
            <p className="text-sm text-slate-500 mt-1">Your procedure videos are ready</p>
          </div>
          <div className="space-y-3">
            {dicomUrl && (
              <a href={dicomUrl} target="_blank" rel="noreferrer">
                <Button variant="outline" fullWidth>
                  <Download className="w-4 h-4" /> Download DICOM File
                </Button>
              </a>
            )}
            {mp4Url && (
              <a href={mp4Url} target="_blank" rel="noreferrer">
                <Button fullWidth>
                  <Video className="w-4 h-4" /> Watch / Download MP4
                </Button>
              </a>
            )}
            {!dicomUrl && !mp4Url && (
              <p className="text-center text-sm text-slate-500">No download links available yet.</p>
            )}
          </div>
        </CardBody>
      </Card>
    </div>
  )
}
