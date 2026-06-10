# Etapa 1: Compilación basada en Go 1.25 (Requerida por tu go.mod)
FROM golang:1.25-alpine AS builder

RUN apk add --no-cache git make

WORKDIR /app

# Copiar archivos de dependencias
COPY go.mod go.sum ./
RUN go mod download

# Copiar el código fuente
COPY . .

# Forzamos manualmente Linux y la arquitectura AMD64 (x86_64) de tu servidor
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o /app/pocketbase main.go

# Etapa 2: Imagen final ligera basada en Alpine (funciona sobre tu Ubuntu 24.04)
FROM alpine:latest

# Instalamos ca-certificates para HTTPS y curl para el healthcheck de Coolify
RUN apk add --no-cache ca-certificates curl

WORKDIR /app

# Copiamos el binario compilado de la etapa anterior
COPY --from=builder /app/pocketbase /app/pocketbase

# Aseguramos permisos de ejecución sobre el archivo binario
RUN chmod +x /app/pocketbase

# Creamos el directorio para el volumen persistente de datos
RUN mkdir -p /app/pb_data

# Exponemos el puerto de red correcto de PocketBase
EXPOSE 8090

# Health check usando curl adaptado a Alpine
HEALTHCHECK --interval=10s --timeout=3s --start-period=15s --retries=3 \
  CMD curl -f http://localhost:8090/api/health || exit 1

# Punto de entrada para el contenedor
ENTRYPOINT ["/app/pocketbase"]

# Comando por defecto para arrancar el servidor
CMD ["serve", "--http=0.0.0.0:8090"]

