import { useAuthStore } from '../store/authStore'
import { authApi } from '../api/endpoints'
import { Card, CardBody } from '../components/Card'
import { Button } from '../components/Button'
import { Badge } from '../components/Badge'
import { Building2, CheckCircle2 } from 'lucide-react'

export function HospitalsPage() {
  const { user, setAuth } = useAuthStore()

  const switchHospital = async (hospitalId: string) => {
    const res = await authApi.switchHospital(hospitalId)
    const updatedUser = { ...user!, current_hospital: res.data.hospital }
    setAuth(res.data.token, updatedUser)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold text-slate-800">Hospitals</h1>
        <p className="text-sm text-slate-500 mt-0.5">Switch between your assigned facilities</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {(user?.hospitals ?? []).map((h) => {
          const isCurrent = h.id === user?.current_hospital?.id
          return (
            <Card key={h.id} className={isCurrent ? 'ring-2 ring-sky-400' : ''}>
              <CardBody className="flex items-center gap-4">
                <div className={`p-3 rounded-xl ${isCurrent ? 'bg-sky-100' : 'bg-slate-100'}`}>
                  <Building2 className={`w-6 h-6 ${isCurrent ? 'text-sky-500' : 'text-slate-400'}`} />
                </div>
                <div className="flex-1 min-w-0">
                  <p className="font-semibold text-slate-800">{h.name}</p>
                  <p className="text-xs text-slate-500 mt-0.5">{h.code}</p>
                </div>
                {isCurrent ? (
                  <Badge variant="success">
                    <CheckCircle2 className="w-3 h-3" /> Current
                  </Badge>
                ) : (
                  <Button variant="outline" size="sm" onClick={() => switchHospital(h.id)}>
                    Switch
                  </Button>
                )}
              </CardBody>
            </Card>
          )
        })}
      </div>

      {(user?.hospitals?.length ?? 0) === 0 && (
        <div className="text-center py-16 text-slate-400">
          <Building2 className="w-10 h-10 mx-auto mb-3 opacity-40" />
          <p className="text-sm">No hospitals assigned to your account</p>
        </div>
      )}
    </div>
  )
}
