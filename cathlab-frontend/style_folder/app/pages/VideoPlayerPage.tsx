import { useState } from 'react';
import { useParams, useNavigate } from 'react-router';
import { Card, CardHeader, CardTitle, CardContent } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { ArrowLeft, Play, Pause, Volume2, VolumeX, Maximize, Download, Share2, Clock, Calendar, User } from 'lucide-react';

export function VideoPlayerPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [isPlaying, setIsPlaying] = useState(false);
  const [isMuted, setIsMuted] = useState(false);

  const video = {
    id: id || 'V-2024-1247',
    title: 'Coronary Angiography',
    patient: 'John Smith',
    patientId: 'MRN-123456',
    hospital: 'St. Mary Hospital',
    date: '2026-05-11',
    duration: '12:34',
    size: '245 MB',
    physician: 'Dr. Emily Roberts',
    notes: 'Standard coronary angiography procedure. Patient showed good tolerance. Left main coronary artery appears normal.'
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="sm" onClick={() => navigate(-1)}>
          <ArrowLeft className="w-4 h-4" />
          Back
        </Button>
        <div className="flex-1">
          <h1 className="text-2xl mb-1">Video Playback</h1>
          <p className="text-sm text-muted-foreground">{video.title}</p>
        </div>
        <Button variant="outline">
          <Download className="w-4 h-4" />
          Download
        </Button>
        <Button variant="outline">
          <Share2 className="w-4 h-4" />
          Share
        </Button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2 space-y-4">
          <Card noPadding className="overflow-hidden">
            <div className="relative bg-black aspect-video">
              <div className="absolute inset-0 flex items-center justify-center">
                <div className="text-center">
                  <div className="w-24 h-24 bg-white/10 rounded-full flex items-center justify-center mb-4 mx-auto backdrop-blur-sm">
                    <Play className="w-12 h-12 text-white ml-1" />
                  </div>
                  <p className="text-white text-sm">DICOM Video Player</p>
                  <p className="text-white/60 text-xs mt-1">Click to play procedure recording</p>
                </div>
              </div>

              <div className="absolute bottom-0 left-0 right-0 bg-gradient-to-t from-black/80 to-transparent p-4">
                <div className="flex items-center gap-4 mb-3">
                  <Button
                    size="sm"
                    variant="ghost"
                    className="text-white hover:bg-white/20"
                    onClick={() => setIsPlaying(!isPlaying)}
                  >
                    {isPlaying ? <Pause className="w-5 h-5" /> : <Play className="w-5 h-5" />}
                  </Button>
                  <div className="flex-1 h-1 bg-white/30 rounded-full">
                    <div className="h-full w-1/3 bg-white rounded-full"></div>
                  </div>
                  <span className="text-white text-sm">4:12 / 12:34</span>
                  <Button
                    size="sm"
                    variant="ghost"
                    className="text-white hover:bg-white/20"
                    onClick={() => setIsMuted(!isMuted)}
                  >
                    {isMuted ? <VolumeX className="w-5 h-5" /> : <Volume2 className="w-5 h-5" />}
                  </Button>
                  <Button size="sm" variant="ghost" className="text-white hover:bg-white/20">
                    <Maximize className="w-5 h-5" />
                  </Button>
                </div>
              </div>
            </div>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle>Procedure Notes</CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {video.notes}
              </p>
            </CardContent>
          </Card>
        </div>

        <div className="space-y-4">
          <Card>
            <CardHeader>
              <CardTitle>Video Information</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="space-y-4">
                <div>
                  <p className="text-xs text-muted-foreground mb-1">Video ID</p>
                  <p className="font-mono text-sm">{video.id}</p>
                </div>

                <div className="pt-4 border-t border-border">
                  <p className="text-xs text-muted-foreground mb-1">Procedure Type</p>
                  <p className="text-sm">{video.title}</p>
                </div>

                <div className="flex items-center gap-2 pt-4 border-t border-border">
                  <Clock className="w-4 h-4 text-muted-foreground" />
                  <div className="flex-1">
                    <p className="text-xs text-muted-foreground">Duration</p>
                    <p className="text-sm">{video.duration}</p>
                  </div>
                </div>

                <div className="flex items-center gap-2">
                  <Calendar className="w-4 h-4 text-muted-foreground" />
                  <div className="flex-1">
                    <p className="text-xs text-muted-foreground">Procedure Date</p>
                    <p className="text-sm">{video.date}</p>
                  </div>
                </div>

                <div className="pt-4 border-t border-border">
                  <p className="text-xs text-muted-foreground mb-1">File Size</p>
                  <p className="text-sm">{video.size}</p>
                </div>

                <div>
                  <p className="text-xs text-muted-foreground mb-1">Format</p>
                  <Badge variant="info">DICOM</Badge>
                </div>
              </div>
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle>Patient Information</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="space-y-4">
                <div className="flex items-center gap-2">
                  <User className="w-4 h-4 text-muted-foreground" />
                  <div className="flex-1">
                    <p className="text-xs text-muted-foreground">Patient Name</p>
                    <p className="text-sm">{video.patient}</p>
                  </div>
                </div>

                <div className="pt-4 border-t border-border">
                  <p className="text-xs text-muted-foreground mb-1">Patient ID</p>
                  <p className="font-mono text-sm">{video.patientId}</p>
                </div>

                <div className="pt-4 border-t border-border">
                  <p className="text-xs text-muted-foreground mb-1">Hospital</p>
                  <p className="text-sm">{video.hospital}</p>
                </div>

                <div className="pt-4 border-t border-border">
                  <p className="text-xs text-muted-foreground mb-1">Physician</p>
                  <p className="text-sm">{video.physician}</p>
                </div>

                <Button
                  variant="outline"
                  fullWidth
                  size="sm"
                  onClick={() => navigate(`/patients/${video.patientId}`)}
                >
                  View Patient Record
                </Button>
              </div>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
