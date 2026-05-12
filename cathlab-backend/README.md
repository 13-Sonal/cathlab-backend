# CathLab Video Management System - Backend

A comprehensive, cloud-based system for managing CathLab medical videos with secure patient access via OTP.

## Overview

This system replaces manual CD burning with a modern, secure, cloud-based solution for:
- Uploading large medical videos (DICOM format, up to 1GB)
- Secure cloud storage on AWS S3
- Multi-hospital support with role-based access control
- Patient access via QR code and OTP verification
- On-demand MP4 conversion for streaming
- Automated lifecycle management

## Technology Stack

- **Backend**: Ruby on Rails 7 (API-only)
- **Database**: PostgreSQL 15 with UUID support
- **Cache/Queue**: Redis + Sidekiq
- **Storage**: AWS S3
- **Notifications**: AWS SNS (SMS)
- **Video Processing**: FFmpeg
- **Containerization**: Docker + Docker Compose

## Features

### For Hospital Staff (Administrators & Doctors)

- **Authentication**: JWT-based with role-based access control
- **Multi-Hospital Support**: Users can access multiple hospitals
- **Video Upload**: Multipart upload for large DICOM files
- **Patient Management**: View and manage patient records
- **Video Access**: Stream, download DICOM or MP4 formats

### For Patients

- **Secure Access**: QR code + OTP verification
- **Multiple Download Options**: DICOM, MP4, or streaming
- **Time-Limited Access**: 1-hour session after OTP verification

### System Features

- **Automatic MP4 Conversion**: On-demand using FFmpeg
- **Lifecycle Management**: Auto-delete MP4 files after 15 days
- **Background Jobs**: Sidekiq for async processing
- **Error Handling**: Structured error responses
- **Health Monitoring**: Health check endpoint

## Setup Instructions

### Prerequisites

- Docker and Docker Compose installed
- AWS Account with S3 and SNS configured
- FFmpeg (included in Docker image)

### Quick Start

1. **Clone the repository**
   ```bash
   cd cathlab_backend
   ```

2. **Configure environment variables**
   ```bash
   cp .env.example .env
   ```
   
   Edit `.env` and update:
   - AWS credentials (AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY)
   - AWS S3 bucket name (AWS_S3_BUCKET)
   - AWS regions
   - Other configuration as needed

3. **Start the application**
   ```bash
   docker-compose up --build
   ```

   This will:
   - Build the Rails application
   - Start PostgreSQL database
   - Start Redis
   - Run database migrations
   - Seed initial data
   - Start Rails server on port 3000
   - Start Sidekiq background worker

4. **Verify the setup**
   ```bash
   curl http://localhost:3000/health
   ```
   
   Should return: `OK`

### Default Login Credentials

After seeding, you can use these credentials:

**Administrator (Multi-hospital access)**
- Username: `admin`
- Password: `password123`
- Access: City General Hospital, Metro Heart Institute

**Doctor**
- Username: `doctor1`
- Password: `password123`
- Access: City General Hospital

**Administrator (Single hospital)**
- Username: `admin2`
- Password: `password123`
- Access: Metro Heart Institute

### Sample Patients

- UHID001: Ramesh Gupta (City General Hospital) - Phone: 9876543220
- UHID002: Sunita Mehta (City General Hospital) - Phone: 9876543221
- UHID003: Arjun Singh (Metro Heart Institute) - Phone: 9876543222

## API Documentation

### Base URL
```
http://localhost:3000/api/v1
```

### Authentication

All authenticated endpoints require:
```
Authorization: Bearer <jwt_token>
X-Hospital-Id: <hospital_id>
```

#### Login
```bash
POST /api/v1/auth/login
Content-Type: application/json

{
  "username": "admin",
  "password": "password123"
}
```

Response:
```json
{
  "token": "jwt_token_here",
  "user": {
    "id": "uuid",
    "name": "Dr. Rajesh Kumar",
    "role": "administrator"
  },
  "hospitals": [
    {
      "id": "uuid",
      "name": "City General Hospital",
      "code": "CGH001"
    }
  ]
}
```

#### Switch Hospital
```bash
POST /api/v1/auth/switch-hospital
Authorization: Bearer <token>
Content-Type: application/json

{
  "hospital_id": "hospital_uuid"
}
```

### Video Upload Flow

#### 1. Initiate Upload
```bash
POST /api/v1/videos/initiate-upload
Authorization: Bearer <token>
X-Hospital-Id: <hospital_id>
Content-Type: application/json

{
  "patient_id": "UHID001",
  "phone": "9876543220",
  "file_name": "video.dcm",
  "file_size": 500000000,
  "registration_no": "REG2024001",
  "patient_name": "Ramesh Gupta"
}
```

Response includes presigned URLs for multipart upload.

#### 2. Upload Chunks
Upload each chunk to the presigned URLs (done by frontend)

#### 3. Complete Upload
```bash
POST /api/v1/videos/:video_id/complete
Authorization: Bearer <token>
Content-Type: application/json

{
  "upload_id": "s3_upload_id",
  "parts": [
    { "part_number": 1, "etag": "etag1" },
    { "part_number": 2, "etag": "etag2" }
  ]
}
```

### Patient Video Access (Public API)

#### 1. Request OTP
```bash
POST /api/v1/public/videos/:qr_code_data/request-access
```

Response:
```json
{
  "message": "OTP sent successfully",
  "phone_masked": "98xxxxx20",
  "expires_in_minutes": 5
}
```

#### 2. Verify OTP
```bash
POST /api/v1/public/videos/:qr_code_data/verify
Content-Type: application/json

{
  "otp": "123456"
}
```

Response includes session_token for subsequent requests.

#### 3. Download/Stream Video
```bash
GET /api/v1/public/videos/:video_id/download-dicom
X-Session-Token: <session_token>

GET /api/v1/public/videos/:video_id/download-mp4
X-Session-Token: <session_token>

GET /api/v1/public/videos/:video_id/stream
X-Session-Token: <session_token>
```

### Patients List
```bash
GET /api/v1/patients
Authorization: Bearer <token>
X-Hospital-Id: <hospital_id>
```

## Development

### Running Tests
```bash
docker-compose exec backend bundle exec rspec
```

### Database Operations
```bash
# Create database
docker-compose exec backend rails db:create

# Run migrations
docker-compose exec backend rails db:migrate

# Seed database
docker-compose exec backend rails db:seed

# Reset database
docker-compose exec backend rails db:reset
```

### Accessing Rails Console
```bash
docker-compose exec backend rails console
```

### Viewing Logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f backend
docker-compose logs -f sidekiq
```

### Stopping Services
```bash
docker-compose down

# Remove volumes as well
docker-compose down -v
```

## Architecture

### Database Schema

- **hospitals**: Hospital information
- **users**: Staff users (administrators, doctors)
- **hospital_users**: Many-to-many relationship
- **patients**: Patient records
- **videos**: Video metadata and S3 references
- **otps**: OTP verification records

### Service Layer

- **AwsS3Service**: S3 multipart upload, presigned URLs
- **AwsSnsService**: SMS notifications via SNS
- **JwtService**: JWT token generation and verification
- **VideoProcessingService**: FFmpeg DICOM to MP4 conversion

### Background Jobs

- **VideoConversionJob**: Convert DICOM to MP4
- **CleanupExpiredMp4Job**: Daily cleanup of expired MP4 files

## Security

- JWT-based authentication
- Role-based access control (Administrator, Doctor)
- OTP verification for patient access
- Time-limited sessions (1 hour)
- Presigned S3 URLs with expiration
- CORS configuration
- Encrypted passwords (bcrypt)

## Configuration

Key environment variables:

- `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`: AWS credentials
- `AWS_S3_BUCKET`: S3 bucket name
- `JWT_SECRET_KEY`: JWT signing key
- `OTP_VALIDITY_MINUTES`: OTP expiration (default: 5)
- `MAX_VIDEO_SIZE_MB`: Maximum video size (default: 1024)
- `MP4_RETENTION_DAYS`: MP4 lifecycle (default: 15)

## Troubleshooting

### Database Connection Issues
```bash
docker-compose restart db
docker-compose exec backend rails db:migrate
```

### Redis Connection Issues
```bash
docker-compose restart redis
docker-compose restart sidekiq
```

### FFmpeg Not Found
FFmpeg is included in the Docker image. If running locally:
```bash
# Ubuntu/Debian
sudo apt-get install ffmpeg

# macOS
brew install ffmpeg
```

## Production Deployment

1. Update all environment variables with production values
2. Set strong SECRET_KEY_BASE and JWT_SECRET_KEY
3. Configure production database credentials
4. Set up AWS S3 bucket with lifecycle policies
5. Configure AWS SNS for SMS in production region
6. Set up SSL/TLS certificates
7. Configure backup strategy for PostgreSQL
8. Set up monitoring and logging

## License

Proprietary - Innvolution Health

## Support

For issues or questions, contact the development team.
