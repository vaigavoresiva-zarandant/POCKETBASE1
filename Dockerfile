# Build stage
FROM golang:1.25.0-alpine AS builder

# Install build dependencies
RUN apk add --no-cache git make

WORKDIR /app

# Copy go mod files
COPY go.mod go.sum ./

# Download dependencies
RUN go mod download

# Copy source code
COPY . .

# Build the PocketBase binary
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /app/pocketbase

# Final stage
FROM alpine:latest

# Install ca-certificates for HTTPS
RUN apk add --no-cache ca-certificates

WORKDIR /app

# Copy the binary from builder
COPY --from=builder /app/pocketbase /app/pocketbase

# Make the binary executable
RUN chmod +x /app/pocketbase

# Create data volume directory
RUN mkdir -p /app/pb_data

# Expose the default PocketBase port
EXPOSE 8090

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8090/api/health || exit 1

# Set the entrypoint
ENTRYPOINT ["/app/pocketbase"]

# Default command - starts the server
CMD ["serve", "--http=0.0.0.0:8090"]
