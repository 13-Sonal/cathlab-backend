# CathLab System - Deployment Guide

## Pre-Deployment Checklist

### AWS Setup

#### 1. Create S3 Bucket
```bash
# Using AWS CLI
aws s3 mb s3://cathlab-videos --region us-east-1

# Set bucket policy (private)
aws s3api put-public-access-block \
  --bucket cathlab-videos \
  --public-access-block-configuration \
  "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
```

#### 2. Configure S3 Lifecycle Policy
Create a lifecycle policy to auto-delete MP4 files after 15 days:

```json
{
  "Rules": [
    {
      "Id": "DeleteExpiredMP4s",
      "Status": "Enabled",
      "Filter": {
        "Prefix": "hospitals/"
      },
      "Expiration": {
        "Days": 15
      },
      "NoncurrentVersionExpiration": {
        "NoncurrentDays": 1
      }
    }
  ]
}
```

#### 3. Create IAM User
Create an IAM user with these permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:GetObject",
        "s3:DeleteObject",
        "s3:ListBucket",
        "s3:CreateMultipartUpload",
        "s3:CompleteMultipartUpload",
        "s3:AbortMultipartUpload",
        "s3:ListMultipartUploadParts"
      ],
      "Resource": [
        "arn:aws:s3:::cathlab-videos",
        "arn:aws:s3:::cathlab-videos/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "sns:Publish"
      ],
      "Resource": "*"
    }
  ]
}
```

#### 4. Configure SNS
```bash
# Set SMS spending limit (optional)
aws sns set-sms-attributes \
  --attributes MonthlySpendLimit=100

# Set default SMS type to Transactional
aws sns set-sms-attributes \
  --attributes DefaultSMSType=Transactional
```

### Environment Configuration

#### 1. Update .env for Production

Create `.env.production`:

```bash
# Database Configuration
DATABASE_HOST=your-db-host
DATABASE_PORT=5432
DATABASE_USERNAME=cathlab_user
DATABASE_PASSWORD=strong_password_here
POSTGRES_DB=cathlab_backend_production

# Rails Configuration
RAILS_ENV=production
RAILS_MAX_THREADS=5
SECRET_KEY_BASE=generate_with_rails_secret
RAILS_LOG_TO_STDOUT=true

# JWT Configuration
JWT_SECRET_KEY=generate_strong_secret_key
JWT_EXPIRATION_HOURS=24

# AWS S3 Configuration
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=your_production_key
AWS_SECRET_ACCESS_KEY=your_production_secret
AWS_S3_BUCKET=cathlab-videos-prod
AWS_S3_REGION=us-east-1

# AWS SNS Configuration
AWS_SNS_REGION=us-east-1

# Video Upload Configuration
MAX_VIDEO_SIZE_MB=1024
CHUNK_SIZE_MB=5
MAX_UPLOAD_CONCURRENT=10

# OTP Configuration
OTP_VALIDITY_MINUTES=5
OTP_MAX_ATTEMPTS=3
OTP_MAX_RESEND=3

# Video Access Configuration
ACCESS_LINK_EXPIRY_HOURS=1
MP4_RETENTION_DAYS=15

# Redis Configuration
REDIS_URL=redis://your-redis-host:6379/0

# FFmpeg Configuration
FFMPEG_PATH=/usr/bin/ffmpeg

# Application URLs
BACKEND_URL=https://api.yourcompany.com
FRONTEND_URL=https://app.yourcompany.com
```

Generate secrets:
```bash
# Generate SECRET_KEY_BASE
docker-compose run --rm backend rails secret

# Generate JWT_SECRET_KEY
openssl rand -hex 64
```

## Docker Deployment

### Option 1: Docker Compose (Single Server)

1. **Update docker-compose.prod.yml:**
```yaml
version: '3.8'

services:
  db:
    image: postgres:15
    environment:
      POSTGRES_USER: ${DATABASE_USERNAME}
      POSTGRES_PASSWORD: ${DATABASE_PASSWORD}
      POSTGRES_DB: ${POSTGRES_DB}
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./backups:/backups
    restart: unless-stopped

  redis:
    image: redis:7-alpine
    volumes:
      - redis_data:/data
    restart: unless-stopped
    command: redis-server --appendonly yes

  backend:
    build: .
    command: bash -c "rm -f tmp/pids/server.pid && bundle exec rails server -b 0.0.0.0 -e production"
    volumes:
      - ./log:/app/log
    ports:
      - "3000:3000"
    depends_on:
      - db
      - redis
    env_file:
      - .env.production
    restart: unless-stopped
    deploy:
      resources:
        limits:
          memory: 2G

  sidekiq:
    build: .
    command: bundle exec sidekiq -e production
    depends_on:
      - db
      - redis
    env_file:
      - .env.production
    restart: unless-stopped
    deploy:
      resources:
        limits:
          memory: 1G

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - ./ssl:/etc/nginx/ssl
    depends_on:
      - backend
    restart: unless-stopped

volumes:
  postgres_data:
  redis_data:
```

2. **Deploy:**
```bash
docker-compose -f docker-compose.prod.yml up -d --build
```

### Option 2: Kubernetes Deployment

See `k8s/` directory for Kubernetes manifests.

## Database Setup

### Initial Setup
```bash
# Create database
docker-compose exec backend rails db:create RAILS_ENV=production

# Run migrations
docker-compose exec backend rails db:migrate RAILS_ENV=production

# Seed initial data (optional)
docker-compose exec backend rails db:seed RAILS_ENV=production
```

### Backup Strategy

#### Automated Daily Backups
```bash
# Add to crontab
0 2 * * * docker exec cathlab_db pg_dump -U cathlab_user cathlab_backend_production | gzip > /backups/cathlab_$(date +\%Y\%m\%d).sql.gz
```

#### Manual Backup
```bash
docker exec cathlab_db pg_dump -U cathlab_user cathlab_backend_production > backup.sql
```

#### Restore from Backup
```bash
docker exec -i cathlab_db psql -U cathlab_user cathlab_backend_production < backup.sql
```

## Monitoring

### Health Checks
```bash
# Backend health
curl https://api.yourcompany.com/health

# Database connection
docker-compose exec backend rails runner "ActiveRecord::Base.connection.execute('SELECT 1')"

# Redis connection
docker-compose exec redis redis-cli ping
```

### Log Monitoring
```bash
# Application logs
docker-compose logs -f backend

# Sidekiq logs
docker-compose logs -f sidekiq

# Database logs
docker-compose logs -f db
```

### Metrics to Monitor
- API response times
- Database query performance
- Redis memory usage
- Sidekiq queue depth
- S3 upload success rate
- OTP delivery success rate
- Disk space usage
- Memory usage

## SSL/TLS Configuration

### Using Let's Encrypt
```bash
# Install certbot
apt-get install certbot python3-certbot-nginx

# Generate certificate
certbot --nginx -d api.yourcompany.com

# Auto-renewal (add to crontab)
0 0 * * * certbot renew --quiet
```

### Nginx Configuration
```nginx
server {
    listen 80;
    server_name api.yourcompany.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name api.yourcompany.com;

    ssl_certificate /etc/letsencrypt/live/api.yourcompany.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.yourcompany.com/privkey.pem;

    client_max_body_size 1024M;

    location / {
        proxy_pass http://backend:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # Timeouts for large file uploads
        proxy_connect_timeout 600;
        proxy_send_timeout 600;
        proxy_read_timeout 600;
    }
}
```

## Performance Optimization

### Database
```ruby
# config/database.yml production settings
production:
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 10 } %>
  prepared_statements: true
  statement_limit: 1000
```

### Redis
```bash
# redis.conf
maxmemory 2gb
maxmemory-policy allkeys-lru
```

### Rails
```ruby
# config/environments/production.rb
config.cache_classes = true
config.eager_load = true
config.log_level = :info
config.active_record.dump_schema_after_migration = false
```

## Security Checklist

- [ ] Change all default passwords
- [ ] Use strong SECRET_KEY_BASE and JWT_SECRET_KEY
- [ ] Enable SSL/TLS
- [ ] Configure firewall (allow only 80, 443)
- [ ] Set up database backups
- [ ] Enable audit logging
- [ ] Configure rate limiting
- [ ] Set up intrusion detection
- [ ] Regular security updates
- [ ] Restrict S3 bucket access
- [ ] Use IAM roles with minimum permissions
- [ ] Enable AWS CloudTrail
- [ ] Configure CORS properly

## Scaling

### Horizontal Scaling
```yaml
# docker-compose.prod.yml
backend:
  deploy:
    replicas: 3
    
sidekiq:
  deploy:
    replicas: 2
```

### Database Scaling
- Enable PostgreSQL replication
- Use read replicas for queries
- Consider connection pooling (PgBouncer)

### Redis Scaling
- Use Redis Cluster for high availability
- Separate Redis instances for cache and queue

## Troubleshooting

### High Memory Usage
```bash
# Check memory usage
docker stats

# Restart service
docker-compose restart backend
```

### Slow Database Queries
```bash
# Enable slow query log
docker-compose exec db psql -U cathlab_user -c "ALTER SYSTEM SET log_min_duration_statement = 1000;"
```

### S3 Upload Failures
- Check AWS credentials
- Verify IAM permissions
- Check S3 bucket policy
- Verify network connectivity

### OTP Not Received
- Verify AWS SNS configuration
- Check phone number format
- Verify SNS spending limits
- Check application logs

## Maintenance

### Regular Tasks
- Weekly: Review logs for errors
- Weekly: Check disk space
- Monthly: Review and optimize database
- Monthly: Update dependencies
- Quarterly: Security audit
- Yearly: DR testing

### Update Procedure
```bash
# 1. Backup database
docker exec cathlab_db pg_dump > backup_before_update.sql

# 2. Pull latest code
git pull origin main

# 3. Rebuild containers
docker-compose build

# 4. Run migrations
docker-compose run backend rails db:migrate

# 5. Restart services
docker-compose up -d
```
