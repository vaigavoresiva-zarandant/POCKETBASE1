# Etapa 1: Compilación basada en Debian para x86_64
FROM golang:1.24-bullseye AS builder

RUN apt-get update && apt-get install -y --no-install-recommends git && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copiar archivos de dependencias
COPY go.mod go.sum ./
RUN go mod download

# Copiar el código fuente
COPY . .

# Forzamos manualmente Linux y AMD64 de forma explícita y estricta
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o /app/pocketbase main.go

# Etapa 2: Imagen final limpia y ligera (Debian Slim para x86_64)
FROM debian:bullseye-slim

# Instalamos ca-certificates para HTTPS y curl para el healthcheck de Coolify
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copiamos el binario compilado de la etapa anterior
COPY --from=builder /app/pocketbase /app/pocketbase

# Aseguramos permisos de ejecución sobre el archivo
RUN chmod +x /app/pocketbase

# Creamos el directorio para el volumen persistente
RUN mkdir -p /app/pb_data

# Exponemos el puerto de red
EXPOSE 8090

# Health check usando curl adaptado a la nueva imagen base
HEALTHCHECK --interval=10s --timeout=3s --start-period=15s --retries=3 \
  CMD curl -f http://localhost:8090/api/health || exit 1

# Punto de entrada para el contenedor
ENTRYPOINT ["/app/pocketbase"]

# Comando por defecto para arrancar el servidor
CMD ["serve", "--http=0.0.0.0:8090"]

