import { Card, CardHeader, CardTitle, CardContent } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { Building2, Video, Users, Activity, Upload, FileVideo, Clock, TrendingUp } from 'lucide-react';
import { useNavigate } from 'react-router';

export function DashboardPage() {
  const navigate = useNavigate();

  const stats = [
    { label: 'Total Videos', value: '1,247', icon: Video, trend: '+12%', color: 'text-blue-600' },
    { label: 'Active Patients', value: '438', icon: Users, trend: '+8%', color: 'text-teal-600' },
    { label: 'Hospitals', value: '12', icon: Building2, trend: '0%', color: 'text-purple-600' },
    { label: 'This Month', value: '89', icon: Upload, trend: '+24%', color: 'text-orange-600' }
  ];

  const recentVideos = [
    { id: 'V-2024-1247', patient: 'John Smith', hospital: 'St. Mary Hospital', date: '2026-05-11', status: 'uploaded' },
    { id: 'V-2024-1246', patient: 'Sarah Johnson', hospital: 'City General', date: '2026-05-10', status: 'processing' },
    { id: 'V-2024-1245', patient: 'Michael Brown', hospital: 'St. Mary Hospital', date: '2026-05-10', status: 'uploaded' },
    { id: 'V-2024-1244', patient: 'Emily Davis', hospital: 'Regional Medical', date: '2026-05-09', status: 'uploaded' }
  ];

  const getStatusBadge = (status: string) => {
    switch (status) {
      case 'uploaded':
        return <Badge variant="success">Uploaded</Badge>;
      case 'processing':
        return <Badge variant="warning">Processing</Badge>;
      default:
        return <Badge variant="default">{status}</Badge>;
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl mb-1">Dashboard</h1>
          <p className="text-sm text-muted-foreground">Welcome back! Here's your overview</p>
        </div>
        <Button onClick={() => navigate('/upload')}>
          <Upload className="w-4 h-4" />
          Upload Video
        </Button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        {stats.map((stat, index) => (
          <Card key={index} className="relative overflow-hidden">
            <div className="flex items-start justify-between">
              <div>
                <p className="text-sm text-muted-foreground mb-1">{stat.label}</p>
                <h3 className="text-3xl mb-2">{stat.value}</h3>
                <div className="flex items-center gap-1 text-sm text-green-600">
                  <TrendingUp className="w-3 h-3" />
                  <span>{stat.trend}</span>
                </div>
              </div>
              <div className={`p-3 bg-muted rounded-xl ${stat.color}`}>
                <stat.icon className="w-6 h-6" />
              </div>
            </div>
          </Card>
        ))}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <Card>
          <CardHeader>
            <CardTitle>Recent Activity</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {recentVideos.slice(0, 5).map((video) => (
                <div key={video.id} className="flex items-start gap-3 pb-4 border-b border-border last:border-0 last:pb-0">
                  <div className="p-2 bg-blue-50 rounded-lg">
                    <FileVideo className="w-5 h-5 text-blue-600" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center justify-between mb-1">
                      <p className="text-sm truncate">{video.patient}</p>
                      {getStatusBadge(video.status)}
                    </div>
                    <p className="text-xs text-muted-foreground">{video.hospital}</p>
                    <div className="flex items-center gap-1 text-xs text-muted-foreground mt-1">
                      <Clock className="w-3 h-3" />
                      {video.date}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>System Status</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              <div className="flex items-center justify-between p-3 bg-green-50 border border-green-200 rounded-lg">
                <div className="flex items-center gap-3">
                  <div className="w-2 h-2 bg-green-600 rounded-full"></div>
                  <div>
                    <p className="text-sm">Storage</p>
                    <p className="text-xs text-muted-foreground">4.2 TB / 10 TB used</p>
                  </div>
                </div>
                <Activity className="w-5 h-5 text-green-600" />
              </div>

              <div className="flex items-center justify-between p-3 bg-green-50 border border-green-200 rounded-lg">
                <div className="flex items-center gap-3">
                  <div className="w-2 h-2 bg-green-600 rounded-full"></div>
                  <div>
                    <p className="text-sm">Upload Service</p>
                    <p className="text-xs text-muted-foreground">Operational</p>
                  </div>
                </div>
                <Activity className="w-5 h-5 text-green-600" />
              </div>

              <div className="flex items-center justify-between p-3 bg-green-50 border border-green-200 rounded-lg">
                <div className="flex items-center gap-3">
                  <div className="w-2 h-2 bg-green-600 rounded-full"></div>
                  <div>
                    <p className="text-sm">Streaming Service</p>
                    <p className="text-xs text-muted-foreground">Operational</p>
                  </div>
                </div>
                <Activity className="w-5 h-5 text-green-600" />
              </div>

              <div className="flex items-center justify-between p-3 bg-blue-50 border border-blue-200 rounded-lg">
                <div className="flex items-center gap-3">
                  <div className="w-2 h-2 bg-blue-600 rounded-full animate-pulse"></div>
                  <div>
                    <p className="text-sm">Processing Queue</p>
                    <p className="text-xs text-muted-foreground">3 videos in queue</p>
                  </div>
                </div>
                <Activity className="w-5 h-5 text-blue-600" />
              </div>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
