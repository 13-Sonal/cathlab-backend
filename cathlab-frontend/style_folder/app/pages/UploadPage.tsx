import { useState } from 'react';
import { Card, CardHeader, CardTitle, CardContent } from '../components/Card';
import { Button } from '../components/Button';
import { Input } from '../components/Input';
import { Select } from '../components/Select';
import { Upload, FileVideo, QrCode, CheckCircle2, AlertCircle } from 'lucide-react';

export function UploadPage() {
  const [uploadStep, setUploadStep] = useState<'form' | 'uploading' | 'success'>('form');
  const [qrGenerated, setQrGenerated] = useState(false);
  const [formData, setFormData] = useState({
    patientName: '',
    patientId: '',
    hospital: '',
    procedureDate: '',
    notes: ''
  });

  const hospitals = [
    { value: '', label: 'Select Hospital' },
    { value: 'st-mary', label: 'St. Mary Hospital' },
    { value: 'city-general', label: 'City General' },
    { value: 'regional-medical', label: 'Regional Medical Center' }
  ];

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setUploadStep('uploading');

    setTimeout(() => {
      setUploadStep('success');
      setQrGenerated(true);
    }, 2000);
  };

  const handleReset = () => {
    setUploadStep('form');
    setQrGenerated(false);
    setFormData({
      patientName: '',
      patientId: '',
      hospital: '',
      procedureDate: '',
      notes: ''
    });
  };

  if (uploadStep === 'uploading') {
    return (
      <div className="max-w-2xl mx-auto">
        <Card>
          <div className="text-center py-12">
            <div className="inline-flex items-center justify-center w-16 h-16 bg-blue-100 rounded-full mb-4">
              <Upload className="w-8 h-8 text-blue-600 animate-pulse" />
            </div>
            <h2 className="text-xl mb-2">Uploading Video</h2>
            <p className="text-sm text-muted-foreground mb-6">Please wait while we process your DICOM video...</p>
            <div className="w-full bg-muted rounded-full h-2 mb-2">
              <div className="bg-primary h-2 rounded-full animate-pulse" style={{ width: '75%' }}></div>
            </div>
            <p className="text-xs text-muted-foreground">Processing metadata and generating QR code...</p>
          </div>
        </Card>
      </div>
    );
  }

  if (uploadStep === 'success') {
    return (
      <div className="max-w-2xl mx-auto">
        <Card>
          <div className="text-center py-8">
            <div className="inline-flex items-center justify-center w-16 h-16 bg-green-100 rounded-full mb-4">
              <CheckCircle2 className="w-8 h-8 text-green-600" />
            </div>
            <h2 className="text-xl mb-2">Upload Successful!</h2>
            <p className="text-sm text-muted-foreground mb-6">Video ID: V-2024-1248</p>

            <div className="bg-muted rounded-xl p-6 mb-6">
              <div className="flex items-center justify-center mb-4">
                <div className="bg-white p-4 rounded-xl shadow-md">
                  <div className="w-48 h-48 bg-gradient-to-br from-blue-100 to-teal-100 flex items-center justify-center rounded-lg">
                    <QrCode className="w-32 h-32 text-primary" />
                  </div>
                </div>
              </div>
              <h3 className="mb-2">Patient Access QR Code</h3>
              <p className="text-sm text-muted-foreground mb-4">
                Share this QR code with the patient for secure access to their video
              </p>
              <div className="flex gap-2 justify-center">
                <Button variant="outline" size="sm">Download QR</Button>
                <Button variant="outline" size="sm">Print</Button>
                <Button variant="outline" size="sm">Email to Patient</Button>
              </div>
            </div>

            <div className="bg-blue-50 border border-blue-200 rounded-lg p-4 mb-6 text-left">
              <div className="flex gap-3">
                <AlertCircle className="w-5 h-5 text-blue-600 flex-shrink-0 mt-0.5" />
                <div>
                  <p className="text-sm mb-1">Access Details</p>
                  <p className="text-xs text-muted-foreground">
                    Access Code: <span className="font-mono bg-white px-2 py-0.5 rounded">INNV-2468-ACFG</span>
                  </p>
                  <p className="text-xs text-muted-foreground mt-1">
                    Valid for 90 days. Patient will need to verify identity via OTP.
                  </p>
                </div>
              </div>
            </div>

            <div className="flex gap-3">
              <Button variant="outline" fullWidth onClick={handleReset}>
                Upload Another
              </Button>
              <Button fullWidth onClick={() => window.location.href = '/patients'}>
                View Patient Record
              </Button>
            </div>
          </div>
        </Card>
      </div>
    );
  }

  return (
    <div className="max-w-2xl mx-auto">
      <div className="mb-6">
        <h1 className="text-2xl mb-1">Upload DICOM Video</h1>
        <p className="text-sm text-muted-foreground">Upload a CathLab procedure video for patient access</p>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Video Upload</CardTitle>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleSubmit} className="space-y-6">
            <div className="border-2 border-dashed border-border rounded-xl p-8 text-center hover:border-primary transition-colors cursor-pointer">
              <FileVideo className="w-12 h-12 text-muted-foreground mx-auto mb-3" />
              <p className="mb-1">Drop DICOM file here or click to browse</p>
              <p className="text-xs text-muted-foreground">Supported formats: .dcm, .dicom (Max 2GB)</p>
              <input type="file" className="hidden" accept=".dcm,.dicom" />
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <Input
                label="Patient Name"
                placeholder="John Smith"
                value={formData.patientName}
                onChange={(e) => setFormData({ ...formData, patientName: e.target.value })}
                required
              />
              <Input
                label="Patient ID"
                placeholder="MRN-123456"
                value={formData.patientId}
                onChange={(e) => setFormData({ ...formData, patientId: e.target.value })}
                required
              />
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <Select
                label="Hospital"
                options={hospitals}
                value={formData.hospital}
                onChange={(e) => setFormData({ ...formData, hospital: e.target.value })}
                required
              />
              <Input
                label="Procedure Date"
                type="date"
                value={formData.procedureDate}
                onChange={(e) => setFormData({ ...formData, procedureDate: e.target.value })}
                required
              />
            </div>

            <div>
              <label className="block text-sm mb-1.5 text-foreground">Procedure Notes</label>
              <textarea
                className="w-full px-4 py-2.5 bg-input-background border border-border rounded-lg focus:outline-none focus:ring-2 focus:ring-ring focus:border-transparent transition-all min-h-[100px]"
                placeholder="Add any relevant notes about the procedure..."
                value={formData.notes}
                onChange={(e) => setFormData({ ...formData, notes: e.target.value })}
              />
            </div>

            <div className="flex gap-3 pt-4">
              <Button type="button" variant="outline" fullWidth onClick={handleReset}>
                Cancel
              </Button>
              <Button type="submit" fullWidth>
                <Upload className="w-4 h-4" />
                Upload & Generate QR
              </Button>
            </div>
          </form>
        </CardContent>
      </Card>
    </div>
  );
}
