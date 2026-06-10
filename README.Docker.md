# Docker Deployment Guide

## Quick Start

### Using Docker Compose (Recommended for local testing)

```bash
# Build and start the container
docker-compose up -d

# View logs
docker-compose logs -f

# Stop the service
docker-compose down
```

PocketBase will be available at `http://localhost:8090`

### Using Docker directly

```bash
# Build the image
docker build -t pocketbase:latest .

# Run the container
docker run -d \
  -p 8090:8090 \
  -v pocketbase_data:/app/pb_data \
  --name pocketbase \
  --restart unless-stopped \
  pocketbase:latest

# View logs
docker logs -f pocketbase

# Stop the container
docker stop pocketbase
```

## Coolify Deployment

The Dockerfile is configured to work with Coolify. The deployment will:

1. Build the Go application from source
2. Create an optimized Alpine Linux image with the compiled binary
3. Expose port 8090
4. Include health checks for monitoring

### Configuration in Coolify

1. Connect your GitHub repository
2. Coolify will automatically detect the Dockerfile
3. Configure the following:
   - **Port**: 8090 (already exposed in Dockerfile)
   - **Memory**: Recommended minimum 256MB
   - **Health Check**: Already configured (checks `/api/health` endpoint)

### Environment Variables (Optional in Coolify)

You can set these in Coolify's environment variables section:
- `POCKETBASE_ENCRYPTION_KEY`: Encryption key for sensitive data
- Any other PocketBase configuration options

## Data Persistence

- The container uses a volume at `/app/pb_data` for persisting:
  - Collections and records
  - User data
  - Uploaded files
  - Logs

In Coolify, ensure this path is mounted to a persistent volume.

## Production Considerations

### Enable HTTPS

To use HTTPS with automatic Let's Encrypt certificates, pass domain(s) as arguments:

```bash
docker run -d \
  -p 80:80 \
  -p 443:443 \
  -v pocketbase_data:/app/pb_data \
  pocketbase:latest \
  serve example.com www.example.com
```

### Resource Recommendations

- **CPU**: 0.5 cores minimum, 1+ core recommended
- **Memory**: 256MB minimum, 512MB+ recommended
- **Storage**: Depends on data volume (20GB recommended for start)

### Monitoring

The image includes health checks. Monitor:
- Container health status
- Port 8090 accessibility
- Volume disk space usage
- Error logs

## Build Details

The Dockerfile uses:
- **Builder Stage**: Go 1.25.0 with Alpine to compile
- **Final Stage**: Lightweight Alpine Linux (~30MB)
- **Binary Size**: ~70MB (stripped for minimal image)

## Troubleshooting

### Port Already in Use
```bash
# Change the exposed port in docker-compose.yml or use:
docker run -p 9090:8090 pocketbase:latest
```

### Volume Issues
```bash
# Check volume
docker volume ls

# Inspect volume
docker volume inspect pocketbase_data

# Remove all volumes (WARNING: deletes data)
docker volume prune
```

### Build Failures
- Ensure Go 1.25.0+ is compatible with your system
- Check available disk space
- Try: `docker build --no-cache -t pocketbase:latest .`

## Additional Resources

- [PocketBase Documentation](https://pocketbase.io)
- [Docker Documentation](https://docs.docker.com)
- [Coolify Documentation](https://coolify.io)
