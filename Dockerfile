# Build stage
FROM --platform=$BUILDPLATFORM golang:1.25.0-alpine AS builder

RUN apk add --no-cache git make

WORKDIR /app

# Copy go mod files
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# ARGs automáticos que Docker inyecta para saber la plataforma destino
ARG TARGETOS
ARG TARGETARCH

# Compilación dinámica adaptada a la arquitectura real de tu servidor Coolify
RUN CGO_ENABLED=0 GOOS=${TARGETOS:-linux} GOARCH=${TARGETARCH} go build -ldflags="-s -w" -o /app/pocketbase main.go

# Final stage
FROM alpine:latest

# Instalar ca-certificates para HTTPS y curl para el healthcheck
RUN apk add --no-cache ca-certificates curl

WORKDIR /app

# Copy the binary from builder
COPY --from=builder /app/pocketbase /app/pocketbase

# Asegurar permisos de ejecución
RUN chmod +x /app/pocketbase

# Create data volume directory
RUN mkdir -p /app/pb_data

# Expose port
EXPOSE 8090

# Health check usando curl
HEALTHCHECK --interval=10s --timeout=3s --start-period=15s --retries=3 \
  CMD curl -f http://localhost:8090/api/health || exit 1

ENTRYPOINT ["/app/pocketbase"]
CMD ["serve", "--http=0.0.0.0:8090"]
