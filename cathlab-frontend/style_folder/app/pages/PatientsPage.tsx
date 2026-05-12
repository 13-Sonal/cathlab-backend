import { useState } from 'react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Input } from '../components/Input';
import { Badge } from '../components/Badge';
import { Table, TableHeader, TableBody, TableRow, TableHead, TableCell } from '../components/Table';
import { EmptyState } from '../components/EmptyState';
import { Search, Users, Eye, Video, Calendar, Building2, Download } from 'lucide-react';
import { useNavigate } from 'react-router';

export function PatientsPage() {
  const navigate = useNavigate();
  const [searchTerm, setSearchTerm] = useState('');

  const patients = [
    {
      id: 'MRN-123456',
      name: 'John Smith',
      hospital: 'St. Mary Hospital',
      videos: 3,
      lastUpload: '2026-05-11',
      status: 'active'
    },
    {
      id: 'MRN-123457',
      name: 'Sarah Johnson',
      hospital: 'City General',
      videos: 5,
      lastUpload: '2026-05-10',
      status: 'active'
    },
    {
      id: 'MRN-123458',
      name: 'Michael Brown',
      hospital: 'St. Mary Hospital',
      videos: 2,
      lastUpload: '2026-05-09',
      status: 'active'
    },
    {
      id: 'MRN-123459',
      name: 'Emily Davis',
      hospital: 'Regional Medical',
      videos: 1,
      lastUpload: '2026-05-08',
      status: 'active'
    },
    {
      id: 'MRN-123460',
      name: 'Robert Wilson',
      hospital: 'City General',
      videos: 4,
      lastUpload: '2026-05-05',
      status: 'archived'
    }
  ];

  const filteredPatients = patients.filter(patient =>
    patient.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
    patient.id.toLowerCase().includes(searchTerm.toLowerCase()) ||
    patient.hospital.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl mb-1">Patients</h1>
          <p className="text-sm text-muted-foreground">Manage patient records and video access</p>
        </div>
        <Button onClick={() => navigate('/upload')}>
          <Video className="w-4 h-4" />
          Add Video
        </Button>
      </div>

      <Card>
        <div className="flex items-center gap-4 mb-6">
          <div className="flex-1 relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 w-5 h-5 text-muted-foreground" />
            <Input
              placeholder="Search by patient name, ID, or hospital..."
              className="pl-10"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          <Button variant="outline">
            <Download className="w-4 h-4" />
            Export
          </Button>
        </div>

        {filteredPatients.length === 0 ? (
          <EmptyState
            icon={<Users className="w-12 h-12" />}
            title="No patients found"
            description="Try adjusting your search criteria"
          />
        ) : (
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Patient ID</TableHead>
                <TableHead>Name</TableHead>
                <TableHead>Hospital</TableHead>
                <TableHead>Videos</TableHead>
                <TableHead>Last Upload</TableHead>
                <TableHead>Status</TableHead>
                <TableHead>Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {filteredPatients.map((patient) => (
                <TableRow key={patient.id}>
                  <TableCell>
                    <span className="font-mono text-xs">{patient.id}</span>
                  </TableCell>
                  <TableCell>{patient.name}</TableCell>
                  <TableCell>
                    <div className="flex items-center gap-2">
                      <Building2 className="w-4 h-4 text-muted-foreground" />
                      {patient.hospital}
                    </div>
                  </TableCell>
                  <TableCell>
                    <div className="flex items-center gap-2">
                      <Video className="w-4 h-4 text-muted-foreground" />
                      {patient.videos}
                    </div>
                  </TableCell>
                  <TableCell>
                    <div className="flex items-center gap-2 text-muted-foreground">
                      <Calendar className="w-4 h-4" />
                      {patient.lastUpload}
                    </div>
                  </TableCell>
                  <TableCell>
                    <Badge variant={patient.status === 'active' ? 'success' : 'default'}>
                      {patient.status}
                    </Badge>
                  </TableCell>
                  <TableCell>
                    <div className="flex items-center gap-2">
                      <Button
                        size="sm"
                        variant="ghost"
                        onClick={() => navigate(`/patients/${patient.id}`)}
                      >
                        <Eye className="w-4 h-4" />
                        View
                      </Button>
                    </div>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <Card>
          <div className="flex items-center gap-4">
            <div className="p-3 bg-blue-100 rounded-xl">
              <Users className="w-6 h-6 text-blue-600" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Total Patients</p>
              <h3 className="text-2xl">438</h3>
            </div>
          </div>
        </Card>
        <Card>
          <div className="flex items-center gap-4">
            <div className="p-3 bg-teal-100 rounded-xl">
              <Video className="w-6 h-6 text-teal-600" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Total Videos</p>
              <h3 className="text-2xl">1,247</h3>
            </div>
          </div>
        </Card>
        <Card>
          <div className="flex items-center gap-4">
            <div className="p-3 bg-purple-100 rounded-xl">
              <Calendar className="w-6 h-6 text-purple-600" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">This Month</p>
              <h3 className="text-2xl">89</h3>
            </div>
          </div>
        </Card>
      </div>
    </div>
  );
}
