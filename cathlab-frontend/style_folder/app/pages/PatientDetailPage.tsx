import { useState } from 'react';
import { useParams, useNavigate } from 'react-router';
import { Card, CardHeader, CardTitle, CardContent } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { Table, TableHeader, TableBody, TableRow, TableHead, TableCell } from '../components/Table';
import { ArrowLeft, Video, QrCode, Mail, Download, Play, Share2, Calendar, Building2, User } from 'lucide-react';

export function PatientDetailPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [showQR, setShowQR] = useState(false);

  const patient = {
    id: id || 'MRN-123456',
    name: 'John Smith',
    dob: '1965-03-15',
    hospital: 'St. Mary Hospital',
    email: 'john.smith@email.com',
    phone: '+1 (555) 123-4567',
    status: 'active'
  };

  const videos = [
    {
      id: 'V-2024-1247',
      procedure: 'Coronary Angiography',
      date: '2026-05-11',
      duration: '12:34',
      size: '245 MB',
      status: 'available',
      accessCode: 'INNV-2468-ACFG'
    },
    {
      id: 'V-2024-1189',
      procedure: 'PCI - LAD Stent',
      date: '2026-04-28',
      duration: '18:22',
      size: '412 MB',
      status: 'available',
      accessCode: 'INNV-1892-XKLD'
    },
    {
      id: 'V-2024-1045',
      procedure: 'Follow-up Angiography',
      date: '2026-03-15',
      duration: '9:15',
      size: '198 MB',
      status: 'available',
      accessCode: 'INNV-4521-MNOP'
    }
  ];

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="sm" onClick={() => navigate('/patients')}>
          <ArrowLeft className="w-4 h-4" />
          Back
        </Button>
        <div className="flex-1">
          <h1 className="text-2xl mb-1">Patient Details</h1>
          <p className="text-sm text-muted-foreground">View and manage patient video records</p>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <Card>
          <CardHeader>
            <CardTitle>Patient Information</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              <div className="flex items-start gap-3">
                <div className="p-2 bg-blue-100 rounded-lg">
                  <User className="w-5 h-5 text-blue-600" />
                </div>
                <div className="flex-1">
                  <p className="text-xs text-muted-foreground">Patient Name</p>
                  <p className="text-sm">{patient.name}</p>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <div className="p-2 bg-teal-100 rounded-lg">
                  <Calendar className="w-5 h-5 text-teal-600" />
                </div>
                <div className="flex-1">
                  <p className="text-xs text-muted-foreground">Date of Birth</p>
                  <p className="text-sm">{patient.dob}</p>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <div className="p-2 bg-purple-100 rounded-lg">
                  <Building2 className="w-5 h-5 text-purple-600" />
                </div>
                <div className="flex-1">
                  <p className="text-xs text-muted-foreground">Hospital</p>
                  <p className="text-sm">{patient.hospital}</p>
                </div>
              </div>

              <div className="pt-4 border-t border-border">
                <div className="flex items-center justify-between mb-2">
                  <p className="text-xs text-muted-foreground">Patient ID</p>
                  <Badge variant="info">{patient.status}</Badge>
                </div>
                <p className="font-mono text-sm">{patient.id}</p>
              </div>

              <div>
                <p className="text-xs text-muted-foreground mb-1">Contact</p>
                <p className="text-sm mb-1">{patient.email}</p>
                <p className="text-sm text-muted-foreground">{patient.phone}</p>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card className="lg:col-span-2">
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle>Video Records</CardTitle>
              <Button size="sm" onClick={() => navigate('/upload')}>
                <Video className="w-4 h-4" />
                Upload New
              </Button>
            </div>
          </CardHeader>
          <CardContent>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Video ID</TableHead>
                  <TableHead>Procedure</TableHead>
                  <TableHead>Date</TableHead>
                  <TableHead>Duration</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead>Actions</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {videos.map((video) => (
                  <TableRow key={video.id}>
                    <TableCell>
                      <span className="font-mono text-xs">{video.id}</span>
                    </TableCell>
                    <TableCell>{video.procedure}</TableCell>
                    <TableCell>{video.date}</TableCell>
                    <TableCell className="text-muted-foreground">{video.duration}</TableCell>
                    <TableCell>
                      <Badge variant="success">{video.status}</Badge>
                    </TableCell>
                    <TableCell>
                      <div className="flex items-center gap-1">
                        <Button
                          size="sm"
                          variant="ghost"
                          onClick={() => navigate(`/video/${video.id}`)}
                        >
                          <Play className="w-4 h-4" />
                        </Button>
                        <Button
                          size="sm"
                          variant="ghost"
                          onClick={() => setShowQR(!showQR)}
                        >
                          <QrCode className="w-4 h-4" />
                        </Button>
                        <Button size="sm" variant="ghost">
                          <Share2 className="w-4 h-4" />
                        </Button>
                      </div>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </CardContent>
        </Card>
      </div>

      {showQR && (
        <Card>
          <CardHeader>
            <CardTitle>Patient Access QR Code</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div className="flex items-center justify-center">
                <div className="bg-white p-6 rounded-xl shadow-md border border-border">
                  <div className="w-64 h-64 bg-gradient-to-br from-blue-100 to-teal-100 flex items-center justify-center rounded-lg">
                    <QrCode className="w-48 h-48 text-primary" />
                  </div>
                </div>
              </div>
              <div className="space-y-4">
                <div>
                  <h4 className="mb-2">Access Instructions</h4>
                  <p className="text-sm text-muted-foreground mb-4">
                    Share this QR code with the patient for secure access to their procedure videos.
                  </p>
                </div>

                <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
                  <p className="text-sm mb-2">Latest Access Code</p>
                  <p className="font-mono text-lg mb-1">INNV-2468-ACFG</p>
                  <p className="text-xs text-muted-foreground">Expires: June 10, 2026</p>
                </div>

                <div className="flex flex-col gap-2">
                  <Button variant="outline" fullWidth>
                    <Download className="w-4 h-4" />
                    Download QR Code
                  </Button>
                  <Button variant="outline" fullWidth>
                    <Mail className="w-4 h-4" />
                    Email to Patient
                  </Button>
                  <Button variant="outline" fullWidth>
                    Generate New Code
                  </Button>
                </div>
              </div>
            </div>
          </CardContent>
        </Card>
      )}
    </div>
  );
}
