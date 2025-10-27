# Docker Configuration for Ventaza Customer App

This directory contains all Docker-related configuration files for the Ventaza Customer Flutter application. The setup provides a complete containerized environment for development, staging, and production deployments.

## 📁 Directory Structure

```
docker_config/
├── Dockerfile                 # Multi-stage Docker build file
├── docker-compose.yml         # Complete service orchestration
├── .dockerignore             # Files to exclude from Docker context
├── nginx.conf                # Nginx configuration for Flutter web
├── nginx-prod.conf           # Production-optimized Nginx config
├── nginx-proxy.conf          # Reverse proxy configuration
├── redis.conf                # Redis configuration
├── prometheus.yml            # Monitoring configuration
├── .env.development          # Development environment variables
├── .env.staging              # Staging environment variables
├── .env.production           # Production environment variables
└── README.md                 # This documentation file
```

## 🚀 Quick Start

### Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+
- At least 4GB RAM available for containers
- 10GB free disk space

### Development Environment

```bash
# Clone the repository
git clone <repository-url>
cd egrocer_customer

# Start development environment
docker-compose --profile development up -d

# View logs
docker-compose logs -f ventaza-customer-dev

# Access the application
open http://localhost:3000
```

### Production Environment

```bash
# Build and start production environment
docker-compose --profile production up -d

# Access the application
open http://localhost
```

## 🔧 Environment Profiles

The Docker setup supports multiple environment profiles:

### Available Profiles

| Profile | Description | Services |
|---------|-------------|----------|
| `development` | Local development with hot reload | App, Redis, Database |
| `production` | Production deployment | App, Nginx Proxy, Redis, Database, Monitoring |
| `staging` | Staging environment | App, Redis, Database |
| `testing` | Automated testing | Test runner, Database |
| `monitoring` | Monitoring stack | Prometheus, Grafana |
| `quality` | Code quality analysis | SonarQube |

### Using Profiles

```bash
# Development only
docker-compose --profile development up -d

# Production with monitoring
docker-compose --profile production --profile monitoring up -d

# Testing environment
docker-compose --profile testing up --abort-on-container-exit

# Multiple profiles
docker-compose --profile development --profile monitoring up -d
```

## 🌍 Environment Configuration

### Environment Files

Each environment has its own configuration file:

- `.env.development` - Development settings
- `.env.staging` - Staging settings  
- `.env.production` - Production settings

### Setting Up Environment Variables

1. **Development:**
   ```bash
   cp .env.development .env.development.local
   # Edit .env.development.local with your local settings
   ```

2. **Production:**
   ```bash
   cp .env.production .env.production.local
   # Edit .env.production.local with actual production secrets
   ```

### Key Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `API_BASE_URL` | Backend API URL | `https://api.ventaza.com` |
| `POSTGRES_PASSWORD` | Database password | `strong_password_123` |
| `REDIS_PASSWORD` | Redis password | `redis_password_456` |
| `JWT_SECRET` | JWT signing secret | `your_jwt_secret_key` |
| `STRIPE_SECRET_KEY` | Stripe payment key | `sk_live_...` |

## 🏗️ Build Process

### Multi-Stage Build

The Dockerfile uses a multi-stage build process:

1. **Flutter Build Stage** - Compiles Flutter web application
2. **Development Stage** - Development environment with hot reload
3. **Production Stage** - Optimized production build with Nginx

### Build Targets

```bash
# Build development image
docker build --target development -t ventaza-customer:dev .

# Build production image
docker build --target production -t ventaza-customer:prod .

# Build with specific Flutter channel
docker build --build-arg FLUTTER_CHANNEL=beta -t ventaza-customer:beta .
```

## 🔄 Common Commands

### Container Management

```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# Restart a specific service
docker-compose restart ventaza-customer-dev

# View service logs
docker-compose logs -f [service-name]

# Execute commands in container
docker-compose exec ventaza-customer-dev flutter --version
```

### Database Operations

```bash
# Access PostgreSQL
docker-compose exec postgres-db psql -U ventaza_user -d ventaza_db

# Backup database
docker-compose exec postgres-db pg_dump -U ventaza_user ventaza_db > backup.sql

# Restore database
docker-compose exec -T postgres-db psql -U ventaza_user -d ventaza_db < backup.sql
```

### Redis Operations

```bash
# Access Redis CLI
docker-compose exec redis-cache redis-cli

# Monitor Redis
docker-compose exec redis-cache redis-cli monitor

# Check Redis info
docker-compose exec redis-cache redis-cli info
```

## 📊 Monitoring

### Prometheus Metrics

Access Prometheus at: `http://localhost:9090`

Key metrics to monitor:
- Application response times
- Database connections
- Redis memory usage
- Container resource usage

### Grafana Dashboards

Access Grafana at: `http://localhost:3001`
- Default credentials: `admin/admin123`
- Pre-configured dashboards for application monitoring

### Health Checks

```bash
# Check application health
curl http://localhost/health

# Check all service health
docker-compose ps
```

## 🔒 Security

### Production Security Checklist

- [ ] Change all default passwords
- [ ] Use strong JWT secrets
- [ ] Enable SSL/TLS certificates
- [ ] Configure firewall rules
- [ ] Enable container security scanning
- [ ] Set up log monitoring
- [ ] Configure backup encryption

### SSL/TLS Setup

1. Obtain SSL certificates
2. Update nginx configuration
3. Configure certificate paths in docker-compose.yml

```yaml
volumes:
  - ./ssl/cert.pem:/etc/ssl/certs/ventaza.crt:ro
  - ./ssl/key.pem:/etc/ssl/private/ventaza.key:ro
```

## 🧪 Testing

### Running Tests

```bash
# Unit tests
docker-compose --profile testing run --rm ventaza-customer-test flutter test

# Integration tests
docker-compose --profile testing run --rm ventaza-customer-test flutter test integration_test/

# Code analysis
docker-compose --profile testing run --rm ventaza-customer-test flutter analyze
```

### Load Testing

```bash
# Using Apache Bench
ab -n 1000 -c 10 http://localhost/

# Using wrk
wrk -t12 -c400 -d30s http://localhost/
```

## 🚨 Troubleshooting

### Common Issues

#### Container Won't Start

```bash
# Check logs
docker-compose logs [service-name]

# Check container status
docker-compose ps

# Rebuild container
docker-compose build --no-cache [service-name]
```

#### Database Connection Issues

```bash
# Check database logs
docker-compose logs postgres-db

# Verify database is running
docker-compose exec postgres-db pg_isready

# Check connection from app
docker-compose exec ventaza-customer-dev ping postgres-db
```

#### Memory Issues

```bash
# Check container resource usage
docker stats

# Increase memory limits in docker-compose.yml
deploy:
  resources:
    limits:
      memory: 2G
```

#### Port Conflicts

```bash
# Check port usage
netstat -tulpn | grep :3000

# Change ports in docker-compose.yml
ports:
  - "3001:3000"  # Use different host port
```

### Performance Optimization

#### Container Performance

```bash
# Monitor container performance
docker stats --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"

# Optimize Docker build
docker build --build-arg BUILDKIT_INLINE_CACHE=1 .
```

#### Database Performance

```bash
# Monitor database performance
docker-compose exec postgres-db psql -U ventaza_user -d ventaza_db -c "SELECT * FROM pg_stat_activity;"

# Optimize database configuration
# Edit postgresql.conf for production settings
```

## 🔄 CI/CD Integration

### GitHub Actions

```yaml
name: Docker Build and Deploy
on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build Docker image
        run: docker build -t ventaza-customer:${{ github.sha }} .
      - name: Run tests
        run: docker-compose --profile testing up --abort-on-container-exit
```

### GitLab CI

```yaml
stages:
  - build
  - test
  - deploy

build:
  stage: build
  script:
    - docker build -t $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA .
    - docker push $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
```

## 📈 Scaling

### Horizontal Scaling

```yaml
# docker-compose.override.yml
services:
  ventaza-customer-prod:
    deploy:
      replicas: 3
    scale: 3
```

### Load Balancing

The nginx-proxy service provides load balancing across multiple application instances.

### Database Scaling

Consider using:
- Read replicas for PostgreSQL
- Redis Cluster for Redis scaling
- Connection pooling (PgBouncer)

## 🔧 Maintenance

### Regular Maintenance Tasks

```bash
# Update base images
docker-compose pull

# Clean up unused images
docker image prune -a

# Clean up unused volumes
docker volume prune

# Backup data volumes
docker run --rm -v ventaza_postgres_data:/data -v $(pwd):/backup alpine tar czf /backup/postgres_backup.tar.gz /data
```

### Log Rotation

Configure log rotation to prevent disk space issues:

```yaml
services:
  ventaza-customer-prod:
    logging:
      driver: "json-file"
      options:
        max-size: "100m"
        max-file: "3"
```

## 📚 Additional Resources

- [Docker Best Practices](https://docs.docker.com/develop/best-practices/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Flutter Docker Guide](https://flutter.dev/docs/deployment/web)
- [Nginx Configuration Guide](https://nginx.org/en/docs/)
- [PostgreSQL Docker Guide](https://hub.docker.com/_/postgres)
- [Redis Docker Guide](https://hub.docker.com/_/redis)

## 🆘 Support

For issues and questions:

1. Check the troubleshooting section above
2. Review container logs: `docker-compose logs [service-name]`
3. Check Docker and Docker Compose versions
4. Consult the main project documentation
5. Create an issue in the project repository

## 📝 License

This Docker configuration is part of the Ventaza Customer application and follows the same license terms.

---

**Note:** Always ensure you have the latest version of this documentation and configuration files. Regular updates may include security patches and performance improvements.