# CathLab Video Management System - System Design Document

## Executive Summary

This document describes the complete architecture and design of the CathLab Video Management System - a cloud-based platform for managing medical videos, replacing manual CD distribution with secure digital access.

## System Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         PRESENTATION LAYER                        │
│  ┌──────────────────┐              ┌──────────────────┐          │
│  │  Hospital Staff  │              │  Patient Access  │          │
│  │   Frontend UI    │              │   Frontend UI    │          │
│  │  (React - TBD)   │              │  (React - TBD)   │          │
│  └──────────────────┘              └──────────────────┘          │
└─────────────────────────────────────────────────────────────────┘
                            │                     │
                            ▼                     ▼
┌─────────────────────────────────────────────────────────────────┐
│                       APPLICATION LAYER                          │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                    Rails API Server                       │   │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────────────┐ │   │
│  │  │   Auth     │  │  Patients  │  │  Video Management  │ │   │
│  │  │Controllers │  │Controllers │  │    Controllers     │ │   │
│  │  └────────────┘  └────────────┘  └────────────────────┘ │   │
│  │  ┌────────────────────────────────────────────────────┐ │   │
│  │  │          Public Access Controller (OTP)            │ │   │
│  │  └────────────────────────────────────────────────────┘ │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                    Service Layer                          │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────┐ │   │
│  │  │   AWS    │  │   AWS    │  │   JWT    │  │  Video  │ │   │
│  │  │    S3    │  │   SNS    │  │ Service  │  │Processing│ │   │
│  │  │ Service  │  │ Service  │  │          │  │ Service  │ │   │
│  │  └──────────┘  └──────────┘  └──────────┘  └─────────┘ │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                            │                     │
                            ▼                     ▼
┌─────────────────────────────────────────────────────────────────┐
│                      BACKGROUND JOBS                             │
│  ┌────────────────────┐         ┌────────────────────┐          │
│  │  Video Conversion  │         │  MP4 Cleanup Job   │          │
│  │   (FFmpeg)         │         │  (Daily Schedule)  │          │
│  └────────────────────┘         └────────────────────┘          │
│                      Sidekiq + Redis                             │
└─────────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│                        DATA LAYER                                │
│  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐    │
│  │  PostgreSQL  │     │    Redis     │     │   AWS S3     │    │
│  │  (Metadata)  │     │  (Queue)     │     │  (Videos)    │    │
│  └──────────────┘     └──────────────┘     └──────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

## Database Schema

### Entity Relationship Diagram

```
┌──────────────┐         ┌──────────────────┐         ┌──────────────┐
│   Hospital   │────────┐│  Hospital_User   │┌────────│     User     │
│              │        ││                  ││        │              │
│ - id (UUID)  │        │├──────────────────┤│        │ - id (UUID)  │
│ - name       │        ││ - hospital_id    ││        │ - username   │
│ - code       │        ││ - user_id        ││        │ - password   │
│ - active     │        ││ - active         ││        │ - role       │
└──────────────┘        │└──────────────────┘│        └──────────────┘
       │                └──────────────────────┘               │
       │                                                       │
       │                                                       │
       │                ┌──────────────┐                      │
       ├────────────────│   Patient    │                      │
       │                │              │                      │
       │                │ - id (UUID)  │                      │
       │                │ - patient_id │                      │
       │                │ - phone      │                      │
       │                │ - name       │                      │
       │                └──────────────┘                      │
       │                       │                              │
       │                       │                              │
       │                ┌──────────────┐                      │
       └────────────────│    Video     │──────────────────────┘
                        │              │         (uploaded_by)
                        │ - id (UUID)  │
                        │ - file_name  │
                        │ - s3_key     │
                        │ - status     │
                        │ - mp4_s3_key │
                        └──────────────┘
                               │
                               │
                        ┌──────────────┐
                        │     OTP      │
                        │              │
                        │ - video_id   │
                        │ - code       │
                        │ - phone      │
                        │ - expires_at │
                        │ - verified   │
                        └──────────────┘
```

## Component Design

### 1. Authentication & Authorization

**Technology**: JWT (JSON Web Tokens)

**Flow**:
```
User Login → Validate Credentials → Generate JWT 
→ Include user_id, role, hospital_id → Return token
→ Client stores token → Include in subsequent requests
```

**Roles**:
- **Administrator**: Upload videos, manage patients, full access
- **Doctor**: View patients and videos, cannot upload

**Multi-Hospital Support**:
- Users can belong to multiple hospitals
- Hospital context via `X-Hospital-Id` header
- Switch hospitals without re-authentication

### 2. Video Upload Pipeline

**Multipart Upload Flow**:
```
1. Initiate Upload
   ├─> Validate file size (<1GB)
   ├─> Create patient record (if new)
   ├─> Generate S3 multipart upload
   ├─> Return presigned URLs for chunks
   └─> Create video record (status: initiated)

2. Client Uploads Chunks
   └─> Direct to S3 using presigned URLs

3. Complete Upload
   ├─> Finalize S3 multipart upload
   ├─> Update video status (completed)
   ├─> Generate QR code data
   └─> Return access credentials
```

**Chunk Size**: 5MB per chunk (configurable)
**Max File Size**: 1GB (1024MB)
**Format**: DICOM (MPEG-2/AVC/H.264)

### 3. Patient Access via OTP

**Access Flow**:
```
1. Scan QR Code → Load access page

2. Request OTP
   ├─> Validate video exists
   ├─> Generate 6-digit OTP
   ├─> Send via AWS SNS (SMS)
   └─> OTP expires in 5 minutes

3. Enter OTP
   ├─> Validate OTP (max 3 attempts)
   ├─> Generate session token (1-hour validity)
   └─> Grant access to video

4. Access Options
   ├─> Download DICOM (original file)
   ├─> Download MP4 (trigger conversion if needed)
   └─> Stream video (MP4 required)
```

**Security Measures**:
- OTP validity: 5 minutes
- Max verification attempts: 3
- Max resend attempts: 3
- Session duration: 1 hour
- Presigned URLs expire after use

### 4. Video Processing (DICOM to MP4)

**Conversion Strategy**: On-demand

**Process**:
```
1. Client requests MP4
   └─> Check if MP4 exists and not expired

2. If MP4 not available:
   ├─> Queue VideoConversionJob
   ├─> Download DICOM from S3
   ├─> Convert using FFmpeg
   │   └─> Codec: H.264, Format: MP4
   ├─> Upload MP4 to S3
   ├─> Update video record
   └─> Set expiration (15 days)

3. If MP4 available:
   └─> Return presigned download/stream URL
```

**FFmpeg Command**:
```bash
ffmpeg -i input.dcm \
  -c:v libx264 \
  -preset medium \
  -crf 23 \
  -c:a aac \
  -b:a 128k \
  -movflags +faststart \
  output.mp4
```

### 5. Background Jobs

**VideoConversionJob**:
- Queue: default
- Trigger: On-demand when MP4 requested
- Process: DICOM → MP4 conversion
- Retry: 3 attempts with exponential backoff

**CleanupExpiredMp4Job**:
- Queue: low_priority
- Schedule: Daily at 2 AM
- Process: Delete MP4s past expiration
- Lifecycle: 15 days retention

### 6. Storage Architecture

**AWS S3 Structure**:
```
cathlab-videos/
  └── hospitals/
      └── {hospital_id}/
          └── patients/
              └── {patient_id}/
                  └── videos/
                      ├── {timestamp}_{filename}.dcm
                      └── {timestamp}_{filename}.mp4
```

**Access Control**:
- Bucket: Private (no public access)
- Access: Presigned URLs only
- Expiration: 1 hour for downloads, 2 hours for streaming

## Security Architecture

### 1. Authentication Security
- Passwords: bcrypt hashing
- JWT: HS256 algorithm
- Token expiry: 24 hours
- Secure secret key storage

### 2. Authorization
- Role-based access control (RBAC)
- Hospital-scoped data access
- OTP for patient access
- Session token validation

### 3. Data Protection
- HTTPS/TLS for all communications
- Private S3 bucket
- Presigned URLs with expiration
- Phone number masking in logs
- No sensitive data in tokens

### 4. API Security
- CORS configuration
- Input validation
- SQL injection prevention (parameterized queries)
- XSS prevention (JSON responses)
- Rate limiting (OTP operations)

## Scalability Considerations

### Horizontal Scaling
- Stateless API servers (scale via load balancer)
- Background jobs (scale Sidekiq workers)
- Database read replicas for queries
- Redis Cluster for job queue

### Vertical Scaling
- Increase container resources
- Database connection pooling
- Optimize database queries
- CDN for static assets

### Storage Scaling
- S3 auto-scales (no limits)
- Lifecycle policies for cleanup
- Multipart upload for large files
- Efficient presigned URL generation

## Performance Optimization

### Database
- UUID primary keys for distributed systems
- Indexed foreign keys
- Composite indexes on frequently queried columns
- Connection pooling

### Caching Strategy
- Redis for session data
- Presigned URL caching (short TTL)
- Database query caching

### API Optimization
- Pagination for list endpoints
- Selective field loading
- Async processing for heavy operations
- Streaming responses for large data

## Monitoring & Logging

### Key Metrics
- API response times (p50, p95, p99)
- Error rates by endpoint
- Video upload success rate
- OTP delivery success rate
- MP4 conversion times
- Storage usage
- Database query performance

### Logging Strategy
- Structured JSON logs
- Log levels: DEBUG, INFO, WARN, ERROR
- Centralized log aggregation
- Sensitive data exclusion

### Health Checks
- `/health` endpoint
- Database connectivity
- Redis connectivity
- S3 access validation

## Disaster Recovery

### Backup Strategy
- Daily PostgreSQL backups
- Point-in-time recovery capability
- S3 versioning for critical files
- Backup retention: 30 days

### Recovery Procedures
- Database restoration from backup
- S3 bucket recovery (versioning)
- Configuration restoration
- Service failover procedures

## Compliance & Privacy

### Data Privacy
- Patient data encryption at rest
- Encrypted data in transit (TLS)
- Access logging and auditing
- Data retention policies

### HIPAA Considerations
- Secure video storage
- Access control and authentication
- Audit trails
- Business Associate Agreements (BAA) with AWS

## Technology Stack Summary

| Layer | Technology | Purpose |
|-------|------------|---------|
| API Framework | Ruby on Rails 7 | RESTful API server |
| Database | PostgreSQL 15 | Relational data storage |
| Cache/Queue | Redis 7 | Background job queue |
| Background Jobs | Sidekiq | Async processing |
| Authentication | JWT | Stateless auth |
| Cloud Storage | AWS S3 | Video file storage |
| SMS Notifications | AWS SNS | OTP delivery |
| Video Processing | FFmpeg | DICOM to MP4 conversion |
| Containerization | Docker | Environment portability |
| Orchestration | Docker Compose | Multi-container management |

## Future Enhancements

### Phase 2 Potential Features
- Real-time video streaming
- Video analytics and insights
- Multi-language support
- Mobile applications (iOS/Android)
- Advanced search and filtering
- Video annotations
- Bulk upload capability
- Email notifications
- Patient portal dashboard
- Integration with PACS systems
- AI-powered video analysis
- Telemedicine integration

## Conclusion

The CathLab Video Management System provides a secure, scalable, and modern solution for medical video management. The architecture supports:

✅ Large file uploads (up to 1GB)
✅ Multi-hospital operations
✅ Secure patient access
✅ On-demand video conversion
✅ Automated lifecycle management
✅ High availability and scalability
✅ Comprehensive security
✅ Easy deployment via Docker

The system is production-ready and can be deployed immediately with proper AWS credentials and configuration.
