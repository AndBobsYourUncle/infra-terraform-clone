FROM golang:1.23-alpine AS builder

WORKDIR /app

# Copy go mod files
COPY go.mod go.sum ./

# Download and verify dependencies (this will generate go.sum entries)
RUN go mod download && go mod verify

# Copy source code
COPY . .

# Ensure all dependencies are available and verified
RUN go mod tidy

# Build the application
RUN CGO_ENABLED=0 GOOS=linux go build -o xds-server ./cmd/server

# Final stage
FROM alpine:3.18

RUN apk --no-cache add ca-certificates tzdata

WORKDIR /app

COPY --from=builder /app/xds-server .

# Create non-root user
RUN adduser -D -s /bin/sh appuser
USER appuser

EXPOSE 18000 8080

CMD ["./xds-server"]