import { Card } from '../components/Card';
import { Badge } from '../components/Badge';
import { Table, TableHeader, TableBody, TableRow, TableHead, TableCell } from '../components/Table';
import { Upload, Download, Eye, QrCode, Clock, User, Video } from 'lucide-react';

export function ActivityPage() {
  const activities = [
    {
      id: 1,
      type: 'upload',
      user: 'Dr. Emily Roberts',
      action: 'Uploaded video',
      target: 'V-2024-1247 for John Smith',
      timestamp: '2026-05-11 14:23',
      status: 'success'
    },
    {
      id: 2,
      type: 'access',
      user: 'Patient: Sarah Johnson',
      action: 'Accessed video',
      target: 'V-2024-1246',
      timestamp: '2026-05-11 13:45',
      status: 'success'
    },
    {
      id: 3,
      type: 'qr',
      user: 'Dr. Michael Chen',
      action: 'Generated QR code',
      target: 'V-2024-1245 for Michael Brown',
      timestamp: '2026-05-11 12:10',
      status: 'success'
    },
    {
      id: 4,
      type: 'view',
      user: 'Dr. Emily Roberts',
      action: 'Viewed patient record',
      target: 'MRN-123456',
      timestamp: '2026-05-11 11:30',
      status: 'success'
    },
    {
      id: 5,
      type: 'upload',
      user: 'Dr. James Wilson',
      action: 'Uploaded video',
      target: 'V-2024-1244 for Emily Davis',
      timestamp: '2026-05-10 16:20',
      status: 'success'
    },
    {
      id: 6,
      type: 'download',
      user: 'Dr. Emily Roberts',
      action: 'Downloaded video',
      target: 'V-2024-1243',
      timestamp: '2026-05-10 15:05',
      status: 'success'
    },
    {
      id: 7,
      type: 'access',
      user: 'Patient: John Smith',
      action: 'Failed access attempt',
      target: 'Invalid OTP',
      timestamp: '2026-05-10 14:12',
      status: 'error'
    },
    {
      id: 8,
      type: 'upload',
      user: 'Dr. Michael Chen',
      action: 'Uploaded video',
      target: 'V-2024-1242 for Robert Wilson',
      timestamp: '2026-05-10 10:45',
      status: 'success'
    }
  ];

  const getActivityIcon = (type: string) => {
    switch (type) {
      case 'upload':
        return <Upload className="w-4 h-4" />;
      case 'download':
        return <Download className="w-4 h-4" />;
      case 'access':
      case 'view':
        return <Eye className="w-4 h-4" />;
      case 'qr':
        return <QrCode className="w-4 h-4" />;
      default:
        return <Video className="w-4 h-4" />;
    }
  };

  const getActivityColor = (type: string) => {
    switch (type) {
      case 'upload':
        return 'text-blue-600 bg-blue-100';
      case 'download':
        return 'text-purple-600 bg-purple-100';
      case 'access':
      case 'view':
        return 'text-teal-600 bg-teal-100';
      case 'qr':
        return 'text-orange-600 bg-orange-100';
      default:
        return 'text-gray-600 bg-gray-100';
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl mb-1">Activity Log</h1>
        <p className="text-sm text-muted-foreground">View all system activities and user actions</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <Card>
          <div className="flex items-center gap-3">
            <div className="p-2 bg-blue-100 rounded-lg">
              <Upload className="w-5 h-5 text-blue-600" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Uploads Today</p>
              <h3 className="text-xl">12</h3>
            </div>
          </div>
        </Card>
        <Card>
          <div className="flex items-center gap-3">
            <div className="p-2 bg-teal-100 rounded-lg">
              <Eye className="w-5 h-5 text-teal-600" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Views Today</p>
              <h3 className="text-xl">45</h3>
            </div>
          </div>
        </Card>
        <Card>
          <div className="flex items-center gap-3">
            <div className="p-2 bg-orange-100 rounded-lg">
              <QrCode className="w-5 h-5 text-orange-600" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">QR Generated</p>
              <h3 className="text-xl">8</h3>
            </div>
          </div>
        </Card>
        <Card>
          <div className="flex items-center gap-3">
            <div className="p-2 bg-red-100 rounded-lg">
              <User className="w-5 h-5 text-red-600" />
            </div>
            <div>
              <p className="text-sm text-muted-foreground">Active Users</p>
              <h3 className="text-xl">23</h3>
            </div>
          </div>
        </Card>
      </div>

      <Card>
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Activity</TableHead>
              <TableHead>User</TableHead>
              <TableHead>Target</TableHead>
              <TableHead>Timestamp</TableHead>
              <TableHead>Status</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {activities.map((activity) => (
              <TableRow key={activity.id}>
                <TableCell>
                  <div className="flex items-center gap-3">
                    <div className={`p-2 rounded-lg ${getActivityColor(activity.type)}`}>
                      {getActivityIcon(activity.type)}
                    </div>
                    <span>{activity.action}</span>
                  </div>
                </TableCell>
                <TableCell>
                  <div className="flex items-center gap-2">
                    <User className="w-4 h-4 text-muted-foreground" />
                    {activity.user}
                  </div>
                </TableCell>
                <TableCell className="font-mono text-xs">{activity.target}</TableCell>
                <TableCell>
                  <div className="flex items-center gap-2 text-muted-foreground">
                    <Clock className="w-4 h-4" />
                    {activity.timestamp}
                  </div>
                </TableCell>
                <TableCell>
                  <Badge variant={activity.status === 'success' ? 'success' : 'error'}>
                    {activity.status}
                  </Badge>
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </Card>
    </div>
  );
}
