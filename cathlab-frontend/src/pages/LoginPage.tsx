import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useAuthStore } from '../store/authStore'
import { authApi } from '../api/endpoints'
import { Card, CardBody } from '../components/Card'
import { Input } from '../components/Input'
import { Button } from '../components/Button'
import { Heart } from 'lucide-react'

export function LoginPage() {
  const navigate = useNavigate()
  const { setAuth } = useAuthStore()
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setError('')
    setLoading(true)
    try {
      const res = await authApi.login(username, password)
      const hospitals = res.data.hospitals ?? []
      const userWithHospitals = {
        ...res.data.user,
        current_hospital: hospitals[0] ?? null,
        hospitals,
      }
      setAuth(res.data.token, userWithHospitals)
      navigate('/dashboard')
    } catch (err: unknown) {
      const msg = (err as { response?: { data?: { message?: string } } })?.response?.data?.message
      setError(msg || 'Invalid credentials')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-sky-50 to-teal-50 p-4">
      <Card className="w-full max-w-md">
        <CardBody>
          <div className="text-center mb-8">
            <div className="inline-flex items-center justify-center w-14 h-14 bg-sky-100 rounded-2xl mb-4">
              <Heart className="w-7 h-7 text-sky-500" />
            </div>
            <h1 className="text-xl font-semibold text-slate-800">Innvolution Health</h1>
            <p className="text-sm text-slate-500 mt-1">CathLab DICOM Video Management</p>
          </div>

          <form onSubmit={handleSubmit} className="space-y-4">
            <Input
              label="Username"
              placeholder="Enter your username"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              required
              autoFocus
            />
            <Input
              label="Password"
              type="password"
              placeholder="Enter your password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />

            {error && (
              <div className="px-3 py-2 bg-red-50 border border-red-200 rounded-lg text-sm text-red-600">
                {error}
              </div>
            )}

            <Button type="submit" fullWidth loading={loading} size="lg">
              Sign In
            </Button>
          </form>

          <p className="text-center text-xs text-slate-400 mt-6">
            Need help? Contact{' '}
            <a href="mailto:support@innvolutionhealth.com" className="text-sky-500 hover:underline">
              support@innvolutionhealth.com
            </a>
          </p>
        </CardBody>
      </Card>
    </div>
  )
}
