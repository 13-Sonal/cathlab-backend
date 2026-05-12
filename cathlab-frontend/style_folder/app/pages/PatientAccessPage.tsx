import { useState } from 'react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Input } from '../components/Input';
import { Shield, Video, CheckCircle2 } from 'lucide-react';

export function PatientAccessPage() {
  const [step, setStep] = useState<'code' | 'otp' | 'success'>('code');
  const [accessCode, setAccessCode] = useState('');
  const [otp, setOtp] = useState('');
  const [email, setEmail] = useState('');

  const handleAccessCodeSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setStep('otp');
  };

  const handleOtpSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setStep('success');
  };

  if (step === 'code') {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 to-teal-50 p-4">
        <Card className="w-full max-w-md">
          <div className="text-center mb-8">
            <div className="inline-flex items-center justify-center w-16 h-16 bg-primary/10 rounded-2xl mb-4">
              <Shield className="w-8 h-8 text-primary" />
            </div>
            <h1 className="text-2xl mb-2">Patient Access Portal</h1>
            <p className="text-sm text-muted-foreground">Enter your access code to view your procedure videos</p>
          </div>

          <form onSubmit={handleAccessCodeSubmit} className="space-y-6">
            <Input
              label="Access Code"
              placeholder="INNV-XXXX-XXXX"
              value={accessCode}
              onChange={(e) => setAccessCode(e.target.value.toUpperCase())}
              helperText="The access code was provided to you by your healthcare provider"
              required
            />

            <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
              <div className="flex gap-3">
                <Shield className="w-5 h-5 text-blue-600 flex-shrink-0 mt-0.5" />
                <div>
                  <p className="text-sm mb-1">Secure Access</p>
                  <p className="text-xs text-muted-foreground">
                    Your medical records are protected. You'll need to verify your identity via email or SMS.
                  </p>
                </div>
              </div>
            </div>

            <Button type="submit" fullWidth>
              Continue
            </Button>
          </form>

          <div className="mt-6 pt-6 border-t border-border text-center">
            <p className="text-sm text-muted-foreground">
              Don't have an access code? Contact your healthcare provider.
            </p>
          </div>
        </Card>
      </div>
    );
  }

  if (step === 'otp') {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 to-teal-50 p-4">
        <Card className="w-full max-w-md">
          <div className="text-center mb-8">
            <div className="inline-flex items-center justify-center w-16 h-16 bg-primary/10 rounded-2xl mb-4">
              <Shield className="w-8 h-8 text-primary" />
            </div>
            <h1 className="text-2xl mb-2">Verify Your Identity</h1>
            <p className="text-sm text-muted-foreground">Enter the verification code sent to your email</p>
          </div>

          <form onSubmit={handleOtpSubmit} className="space-y-6">
            <Input
              label="Email Address"
              type="email"
              placeholder="your@email.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />

            <div className="bg-green-50 border border-green-200 rounded-lg p-4 text-center">
              <p className="text-sm mb-1">Verification code sent!</p>
              <p className="text-xs text-muted-foreground">
                Check your inbox for the 6-digit code
              </p>
            </div>

            <Input
              label="Verification Code"
              placeholder="000000"
              value={otp}
              onChange={(e) => setOtp(e.target.value.replace(/\D/g, '').slice(0, 6))}
              maxLength={6}
              required
            />

            <div className="flex gap-3">
              <Button type="button" variant="outline" fullWidth onClick={() => setStep('code')}>
                Back
              </Button>
              <Button type="submit" fullWidth>
                Verify & Access
              </Button>
            </div>
          </form>

          <div className="mt-6 text-center">
            <button className="text-sm text-primary hover:underline">
              Didn't receive the code? Resend
            </button>
          </div>
        </Card>
      </div>
    );
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 to-teal-50 p-4">
      <Card className="w-full max-w-2xl">
        <div className="text-center mb-8">
          <div className="inline-flex items-center justify-center w-16 h-16 bg-green-100 rounded-2xl mb-4">
            <CheckCircle2 className="w-8 h-8 text-green-600" />
          </div>
          <h1 className="text-2xl mb-2">Access Granted</h1>
          <p className="text-sm text-muted-foreground">Welcome! You can now view your procedure videos</p>
        </div>

        <div className="space-y-4">
          <Card className="bg-muted">
            <div className="flex items-start gap-4">
              <div className="p-3 bg-blue-100 rounded-lg">
                <Video className="w-6 h-6 text-blue-600" />
              </div>
              <div className="flex-1">
                <h3 className="mb-1">Coronary Angiography</h3>
                <p className="text-sm text-muted-foreground mb-2">May 11, 2026 • Duration: 12:34</p>
                <Button size="sm">
                  <Video className="w-4 h-4" />
                  Watch Video
                </Button>
              </div>
            </div>
          </Card>

          <Card className="bg-muted">
            <div className="flex items-start gap-4">
              <div className="p-3 bg-blue-100 rounded-lg">
                <Video className="w-6 h-6 text-blue-600" />
              </div>
              <div className="flex-1">
                <h3 className="mb-1">PCI - LAD Stent</h3>
                <p className="text-sm text-muted-foreground mb-2">April 28, 2026 • Duration: 18:22</p>
                <Button size="sm">
                  <Video className="w-4 h-4" />
                  Watch Video
                </Button>
              </div>
            </div>
          </Card>
        </div>

        <div className="mt-6 pt-6 border-t border-border">
          <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
            <p className="text-sm mb-1">Important Information</p>
            <p className="text-xs text-muted-foreground">
              These videos are for your personal medical records. Please do not share or distribute them.
              If you have questions about your procedure, please contact your healthcare provider.
            </p>
          </div>
        </div>
      </Card>
    </div>
  );
}
