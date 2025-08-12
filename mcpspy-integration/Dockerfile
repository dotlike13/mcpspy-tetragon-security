FROM golang:1.24-alpine AS builder

# Install build dependencies
RUN apk add --no-cache \
    clang \
    llvm \
    libbpf-dev \
    linux-headers \
    make \
    git

WORKDIR /app

# Copy MCPSpy source
COPY external/MCPSpy/ ./

# Build MCPSpy
RUN make all

# Runtime image
FROM alpine:latest

# Install runtime dependencies
RUN apk add --no-cache \
    ca-certificates \
    libbpf

# Create non-root user
RUN addgroup -g 1001 -S mcpspy && \
    adduser -S mcpspy -u 1001 -G mcpspy

WORKDIR /app

# Copy binary from builder
COPY --from=builder /app/bin/mcpspy /usr/local/bin/mcpspy

# Copy integration scripts
COPY mcpspy-integration/scripts/ ./scripts/
COPY mcpspy-integration/config/ ./config/

# Make scripts executable
RUN chmod +x ./scripts/*.sh

# MCPSpy needs root privileges for eBPF
USER root

EXPOSE 8080

CMD ["./scripts/start-mcpspy.sh"]