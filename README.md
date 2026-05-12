# CathLab — DICOM Video Management System

A full-stack web application for cardiac catheterization labs to manage DICOM procedure videos, patient records, and provide secure patient access to their recordings via QR code + OTP.

---

## Project Structure

```
cathlab/
├── cathlab-backend/    # Rails 7 API
├── cathlab-frontend/   # React 18 SPA
└── docker-compose.yml  # (inside cathlab-backend/)
```

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Backend | Ruby 3.2.0 · Rails 7.0.10 · PostgreSQL 15 · Redis 7 |
| Background Jobs | Sidekiq 7 · Sidekiq-Scheduler |
| Storage | AWS S3 (chunked multipart upload) |
| SMS / OTP | AWS SNS |
| Video Processing | ffmpeg (DICOM → MP4 conversion) |
| Frontend | Vite 5 · React 18 · TypeScript · Tailwind CSS v4 |
| State Management | Zustand |
| HTTP Client | Axios |
| Auth | JWT (Bearer token) |
| Web Server | nginx (Alpine) |
| Containerization | Docker · Docker Compose |

---

## Features

- **JWT Authentication** — username/password login with hospital-scoped tokens
- **Multi-hospital Support** — users can belong to multiple hospitals and switch context
- **Patient CRUD** — UUID primary keys, masked phone/DOB in list responses
- **DICOM Video Upload** — chunked multipart upload directly to S3 (5 MB parts, up to 1 GB)
- **QR Code Generation** — each video gets a unique access QR linking to the patient portal
- **Public Patient Access** — QR code → OTP SMS to patient's phone → signed S3 download URL
- **MP4 Conversion** — background Sidekiq job converts DICOM to MP4 via ffmpeg
- **Auto Cleanup** — scheduled job purges expired MP4s (configurable retention days)

---

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) ≥ 24
- [Docker Compose](https://docs.docker.com/compose/) v2 (included with Docker Desktop)
- AWS account with:
  - IAM user with S3 + SNS permissions (see `cathlab-backend/docs/aws-iam-policy.json`)
  - S3 bucket created in your region
  - SNS enabled for SMS in your region

---

## Quick Start

### 1. Clone the repo

```bash
git clone git@github.com:13-Sonal/cathlab-backend.git cathlab
cd cathlab
```

### 2. Set up environment files

All secrets live in `cathlab-backend/.env.d/`. Copy the example files and fill in real values:

```bash
cd cathlab-backend/.env.d

cp app.env.example app.env
cp aws.env.example aws.env
cp database.env.example database.env
cp redis.env.example redis.env
cp system.env.example system.env
```

**`app.env`** — generate the two secrets:
```bash
# Inside cathlab-backend/
docker compose run --rm backend bundle exec rails secret   # → SECRET_KEY_BASE
openssl rand -hex 64                                       # → JWT_SECRET_KEY
```

**`aws.env`** — fill in your AWS credentials:
```env
AWS_ACCESS_KEY_ID=your_key
AWS_SECRET_ACCESS_KEY=your_secret
AWS_S3_BUCKET=your-bucket-name
AWS_S3_REGION=ap-south-1
AWS_SNS_REGION=ap-south-1
```

**`database.env`** — default values work as-is for Docker:
```env
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=postgres
POSTGRES_DB=cathlab_backend_development
```

**`redis.env`** — default works as-is for Docker:
```env
REDIS_URL=redis://localhost:6379/0
```

**`system.env`** — ffmpeg is pre-installed in the Docker image:
```env
FFMPEG_PATH=/usr/bin/ffmpeg
```

### 3. Build and start all containers

```bash
cd cathlab-backend
docker compose up --build
```

This automatically:
- Starts PostgreSQL, Redis, Rails backend, Sidekiq, and nginx frontend
- Runs `db:migrate` on first boot
- Seeds the database with sample hospitals, users, and patients

### 4. Open the app

| Service | URL |
|---------|-----|
| Frontend | http://localhost:3001 |
| Backend API | http://localhost:3000/api/v1 |
| Health check | http://localhost:3000/health |

---

## Default Login Credentials

> Created automatically by the database seed on first boot.

| Username | Password | Role | Access |
|----------|----------|------|--------|
| `admin` | `password123` | Administrator | City General Hospital + Metro Heart Institute |
| `doctor1` | `password123` | Doctor | City General Hospital |
| `admin2` | `password123` | Administrator | Metro Heart Institute |

> **Note:** Only `administrator` role users can upload videos.

---

## Ports (Host)

| Service | Host Port | Container Port |
|---------|-----------|----------------|
| Frontend (nginx) | 3001 | 80 |
| Backend (Rails) | 3000 | 3000 |
| PostgreSQL | 5437 | 5432 |
| Redis | 6380 | 6379 |

---

## Useful Commands

```bash
# Start all services (detached)
docker compose up -d

# View logs
docker compose logs -f backend       # Rails server
docker compose logs -f sidekiq       # Background jobs
docker compose logs -f frontend      # nginx access logs
docker compose logs -f backend sidekiq  # Combined

# Rails console
docker compose exec backend rails console

# Run database migrations
docker compose exec backend rails db:migrate

# Re-seed the database
docker compose exec backend rails db:seed

# Stop all services
docker compose down

# Stop and remove volumes (full reset)
docker compose down -v
```

---

## API Overview

```
POST   /api/v1/auth/login              { username, password } → { token, user, hospitals }
POST   /api/v1/auth/switch-hospital    { hospital_id } → { token, hospital }

GET    /api/v1/patients                ?page=&search=
POST   /api/v1/patients
GET    /api/v1/patients/:id

GET    /api/v1/videos                  ?page=
GET    /api/v1/videos/:id
POST   /api/v1/videos/initiate-upload  → { video_id, upload_id, presigned_urls[] }
POST   /api/v1/videos/:id/complete     { upload_id, parts[] }
GET    /api/v1/videos/:id/download-dicom
GET    /api/v1/videos/:id/download-mp4

POST   /api/v1/public/videos/:code/request-access   (sends OTP to patient phone)
POST   /api/v1/public/videos/:code/verify            { otp } → { session_token, video_id }
GET    /api/v1/public/videos/:id/download-dicom      ?session_token=
GET    /api/v1/public/videos/:id/download-mp4        ?session_token=
```

Full API documentation: [`cathlab-backend/docs/API_DOCUMENTATION.md`](cathlab-backend/docs/API_DOCUMENTATION.md)

---

## Environment Variables Reference

| File | Key Variables |
|------|--------------|
| `app.env` | `SECRET_KEY_BASE`, `JWT_SECRET_KEY`, `JWT_EXPIRATION_HOURS`, `MAX_VIDEO_SIZE_MB`, `CHUNK_SIZE_MB` |
| `aws.env` | `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_S3_BUCKET`, `AWS_S3_REGION`, `AWS_SNS_REGION` |
| `database.env` | `DATABASE_USERNAME`, `DATABASE_PASSWORD`, `POSTGRES_DB` |
| `redis.env` | `REDIS_URL` |
| `system.env` | `FFMPEG_PATH` |

---

## Running Tests

```bash
cd cathlab-backend
docker compose run --rm backend bundle exec rspec
```

Current coverage: **89.1%** · 207 tests passing

---

## Production Deployment Notes

- Set `RAILS_ENV=production` in `app.env`
- Set `FRONTEND_URL` to your production domain in `app.env`
- Use a managed PostgreSQL instance (RDS, Cloud SQL, etc.) — update `database.env`
- Use a managed Redis instance (ElastiCache, etc.) — update `redis.env`
- Point nginx proxy in `cathlab-frontend/nginx.conf` to your backend domain
- See [`cathlab-backend/docs/DEPLOYMENT_GUIDE.md`](cathlab-backend/docs/DEPLOYMENT_GUIDE.md)
