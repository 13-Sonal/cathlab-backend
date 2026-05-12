import { Card, CardHeader, CardTitle, CardContent } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { Building2, Users, Video, CheckCircle2 } from 'lucide-react';

export function HospitalsPage() {
  const hospitals = [
    {
      id: 'st-mary',
      name: 'St. Mary Hospital',
      location: 'New York, NY',
      patients: 156,
      videos: 478,
      status: 'active',
      isCurrent: true
    },
    {
      id: 'city-general',
      name: 'City General',
      location: 'Boston, MA',
      patients: 124,
      videos: 389,
      status: 'active',
      isCurrent: false
    },
    {
      id: 'regional-medical',
      name: 'Regional Medical Center',
      location: 'Chicago, IL',
      patients: 98,
      videos: 267,
      status: 'active',
      isCurrent: false
    },
    {
      id: 'university-hospital',
      name: 'University Hospital',
      location: 'Philadelphia, PA',
      patients: 60,
      videos: 113,
      status: 'active',
      isCurrent: false
    }
  ];

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl mb-1">Hospitals</h1>
        <p className="text-sm text-muted-foreground">Manage hospital locations and switch between facilities</p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {hospitals.map((hospital) => (
          <Card key={hospital.id} className={hospital.isCurrent ? 'ring-2 ring-primary' : ''}>
            <CardHeader>
              <div className="flex items-start justify-between">
                <div className="flex items-start gap-3">
                  <div className="p-3 bg-blue-100 rounded-xl">
                    <Building2 className="w-6 h-6 text-blue-600" />
                  </div>
                  <div>
                    <CardTitle className="mb-1">{hospital.name}</CardTitle>
                    <p className="text-sm text-muted-foreground">{hospital.location}</p>
                  </div>
                </div>
                {hospital.isCurrent && (
                  <Badge variant="success">
                    <CheckCircle2 className="w-3 h-3 mr-1" />
                    Current
                  </Badge>
                )}
              </div>
            </CardHeader>
            <CardContent>
              <div className="grid grid-cols-2 gap-4 mb-4">
                <div className="flex items-center gap-2">
                  <Users className="w-4 h-4 text-muted-foreground" />
                  <div>
                    <p className="text-sm text-muted-foreground">Patients</p>
                    <p className="text-lg">{hospital.patients}</p>
                  </div>
                </div>
                <div className="flex items-center gap-2">
                  <Video className="w-4 h-4 text-muted-foreground" />
                  <div>
                    <p className="text-sm text-muted-foreground">Videos</p>
                    <p className="text-lg">{hospital.videos}</p>
                  </div>
                </div>
              </div>

              {!hospital.isCurrent && (
                <Button variant="outline" fullWidth>
                  Switch to {hospital.name}
                </Button>
              )}
              {hospital.isCurrent && (
                <Button variant="ghost" fullWidth disabled>
                  Active Hospital
                </Button>
              )}
            </CardContent>
          </Card>
        ))}
      </div>
    </div>
  );
}
