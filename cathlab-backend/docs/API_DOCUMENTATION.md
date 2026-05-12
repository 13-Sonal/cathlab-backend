# CathLab API Documentation

## Base URL
```
http://localhost:3000/api/v1
```

## Authentication

Most endpoints require JWT authentication. Include the token in the Authorization header:
```
Authorization: Bearer <jwt_token>
```

For hospital-scoped operations, also include:
```
X-Hospital-Id: <hospital_uuid>
```

## Error Responses

All errors follow this structure:
```json
{
  "error_code": "ERROR_CODE",
  "message": "Human-readable error message",
  "details": "Optional additional details"
}
```

### Common Error Codes
- `UNAUTHORIZED` (401): Missing or invalid authentication
- `FORBIDDEN` (403): Insufficient permissions
- `NOT_FOUND` (404): Resource not found
- `INVALID_INPUT` (400): Invalid request parameters
- `FILE_TOO_LARGE` (413): File exceeds maximum size
- `PROCESSING_FAILED` (500): Server processing error

## Endpoints

### Authentication

#### POST /auth/login
Authenticate user and receive JWT token.

**Request:**
```json
{
  "username": "admin",
  "password": "password123"
}
```

**Response (200):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "user": {
    "id": "uuid",
    "name": "Dr. Rajesh Kumar",
    "username": "admin",
    "role": "administrator",
    "email": "rajesh@hospital.com"
  },
  "hospitals": [
    {
      "id": "hospital-uuid",
      "name": "City General Hospital",
      "code": "CGH001"
    }
  ]
}
```

**Errors:**
- 401: Invalid credentials
- 401: Account inactive

#### POST /auth/switch-hospital
Switch active hospital context.

**Headers:**
```
Authorization: Bearer <token>
```

**Request:**
```json
{
  "hospital_id": "hospital-uuid"
}
```

**Response (200):**
```json
{
  "message": "Hospital switched successfully",
  "token": "new-jwt-token",
  "hospital": {
    "id": "hospital-uuid",
    "name": "City General Hospital",
    "code": "CGH001"
  }
}
```

### Patients

#### GET /patients
List all patients for the current hospital.

**Headers:**
```
Authorization: Bearer <token>
X-Hospital-Id: <hospital-uuid>
```

**Query Parameters:**
- `page` (optional): Page number (default: 1)
- `per_page` (optional): Items per page (default: 20)

**Response (200):**
```json
{
  "patients": [
    {
      "id": "patient-uuid",
      "patient_id": "UHID001",
      "registration_no": "REG2024001",
      "name": "Ramesh Gupta",
      "phone": "98xxxxx20",
      "email": "ramesh@example.com",
      "date_of_birth": "1965-05-15",
      "gender": "Male",
      "videos": [
        {
          "video_id": "video-uuid",
          "file_name": "procedure_20240101.dcm",
          "file_size": 524288000,
          "file_size_mb": 500.0,
          "status": "completed",
          "uploaded_at": "2024-01-01T10:30:00Z",
          "uploaded_by": "Dr. Rajesh Kumar"
        }
      ]
    }
  ],
  "pagination": {
    "current_page": 1,
    "total_pages": 5,
    "total_count": 100
  }
}
```

#### GET /patients/:id
Get detailed patient information.

**Headers:**
```
Authorization: Bearer <token>
X-Hospital-Id: <hospital-uuid>
```

**Response (200):**
```json
{
  "patient": {
    "id": "patient-uuid",
    "patient_id": "UHID001",
    "registration_no": "REG2024001",
    "name": "Ramesh Gupta",
    "phone": "9876543220",
    "email": "ramesh@example.com",
    "date_of_birth": "1965-05-15",
    "gender": "Male",
    "medical_history": "Previous cardiac procedures...",
    "videos": [
      {
        "video_id": "video-uuid",
        "file_name": "procedure_20240101.dcm",
        "file_size_mb": 500.0,
        "status": "completed",
        "uploaded_at": "2024-01-01T10:30:00Z",
        "qr_code_data": "secure-qr-code-string",
        "access_url": "http://localhost:3001/access/secure-qr-code-string"
      }
    ]
  }
}
```

### Videos (Authenticated)

#### POST /videos/initiate-upload
Initiate multipart video upload.

**Headers:**
```
Authorization: Bearer <token>
X-Hospital-Id: <hospital-uuid>
```

**Permissions:** Administrator only

**Request:**
```json
{
  "patient_id": "UHID001",
  "phone": "9876543220",
  "file_name": "cardiac_procedure.dcm",
  "file_size": 524288000,
  "registration_no": "REG2024001",
  "patient_name": "Ramesh Gupta"
}
```

**Response (201):**
```json
{
  "video_id": "video-uuid",
  "upload_id": "s3-multipart-upload-id",
  "chunk_size": 5242880,
  "total_parts": 100,
  "presigned_urls": [
    {
      "part_number": 1,
      "url": "https://s3.amazonaws.com/presigned-url-1"
    },
    {
      "part_number": 2,
      "url": "https://s3.amazonaws.com/presigned-url-2"
    }
  ],
  "status": "initiated"
}
```

**Errors:**
- 413: File too large (exceeds 1GB)
- 400: Invalid input parameters

#### POST /videos/:id/complete
Complete multipart upload after all chunks uploaded.

**Headers:**
```
Authorization: Bearer <token>
```

**Permissions:** Administrator only

**Request:**
```json
{
  "upload_id": "s3-multipart-upload-id",
  "parts": [
    {
      "part_number": 1,
      "etag": "etag-from-s3-1"
    },
    {
      "part_number": 2,
      "etag": "etag-from-s3-2"
    }
  ]
}
```

**Response (200):**
```json
{
  "video_id": "video-uuid",
  "status": "completed",
  "qr_code_data": "secure-qr-code-string",
  "access_url": "http://localhost:3001/access/secure-qr-code-string"
}
```

#### GET /videos/:id/download-dicom
Get presigned URL for DICOM download.

**Headers:**
```
Authorization: Bearer <token>
X-Hospital-Id: <hospital-uuid>
```

**Response (200):**
```json
{
  "download_url": "https://s3.amazonaws.com/presigned-download-url",
  "file_name": "cardiac_procedure.dcm",
  "expires_in": 3600
}
```

#### GET /videos/:id/download-mp4
Get presigned URL for MP4 download. Triggers conversion if not available.

**Headers:**
```
Authorization: Bearer <token>
X-Hospital-Id: <hospital-uuid>
```

**Response (200 - MP4 Available):**
```json
{
  "download_url": "https://s3.amazonaws.com/presigned-mp4-url",
  "file_name": "cardiac_procedure.mp4",
  "expires_in": 3600
}
```

**Response (202 - Processing):**
```json
{
  "status": "processing",
  "message": "MP4 conversion in progress. Please check back shortly."
}
```

#### GET /videos/:id/stream
Get streaming URL for video. Triggers MP4 conversion if needed.

**Headers:**
```
Authorization: Bearer <token>
X-Hospital-Id: <hospital-uuid>
```

**Response (200):**
```json
{
  "stream_url": "https://s3.amazonaws.com/presigned-stream-url",
  "file_name": "cardiac_procedure.dcm",
  "expires_in": 7200
}
```

### Public Video Access (No Authentication)

#### POST /public/videos/:qr_code_data/request-access
Request OTP for video access. OTP sent via SMS.

**Parameters:**
- `:qr_code_data` - QR code string or video ID

**Response (200):**
```json
{
  "message": "OTP sent successfully",
  "phone_masked": "98xxxxx20",
  "expires_in_minutes": 5
}
```

**Errors:**
- 404: Video not found
- 400: Video not available
- 429: Maximum resend attempts exceeded

#### POST /public/videos/:qr_code_data/verify
Verify OTP and receive session token.

**Request:**
```json
{
  "otp": "123456"
}
```

**Response (200):**
```json
{
  "message": "OTP verified successfully",
  "access_granted": true,
  "session_token": "secure-session-token",
  "video_id": "video-uuid",
  "patient_name": "Ramesh Gupta",
  "file_name": "cardiac_procedure.dcm"
}
```

**Errors:**
- 401: Invalid OTP
- 401: OTP expired
- 401: Maximum attempts exceeded

#### GET /public/videos/:video_id/download-dicom
Download DICOM file (requires valid session).

**Headers:**
```
X-Session-Token: <session-token>
```

**Response (200):**
```json
{
  "download_url": "https://s3.amazonaws.com/presigned-url",
  "file_name": "cardiac_procedure.dcm",
  "expires_in": 3600
}
```

#### GET /public/videos/:video_id/download-mp4
Download MP4 file (requires valid session).

**Headers:**
```
X-Session-Token: <session-token>
```

**Response (200):**
```json
{
  "download_url": "https://s3.amazonaws.com/presigned-mp4-url",
  "file_name": "cardiac_procedure.mp4",
  "expires_in": 3600
}
```

**Response (202 - Processing):**
```json
{
  "status": "processing",
  "message": "MP4 conversion in progress. Please check back shortly."
}
```

#### GET /public/videos/:video_id/stream
Stream video (requires valid session).

**Headers:**
```
X-Session-Token: <session-token>
```

**Response (200):**
```json
{
  "stream_url": "https://s3.amazonaws.com/presigned-stream-url",
  "file_name": "cardiac_procedure.dcm",
  "expires_in": 7200
}
```

## Rate Limiting

### OTP Operations
- **Request OTP**: 3 requests per video session
- **Verify OTP**: 3 attempts per OTP
- **OTP Validity**: 5 minutes

### Session Tokens
- **Validity**: 1 hour after OTP verification
- **Re-authentication**: Required after expiration

## Testing with cURL

### Login
```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"password123"}'
```

### List Patients
```bash
curl http://localhost:3000/api/v1/patients \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "X-Hospital-Id: HOSPITAL_UUID"
```

### Request OTP (Public)
```bash
curl -X POST http://localhost:3000/api/v1/public/videos/QR_CODE_DATA/request-access
```

### Verify OTP (Public)
```bash
curl -X POST http://localhost:3000/api/v1/public/videos/QR_CODE_DATA/verify \
  -H "Content-Type: application/json" \
  -d '{"otp":"123456"}'
```
