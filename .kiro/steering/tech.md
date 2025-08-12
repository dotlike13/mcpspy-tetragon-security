# Technology Stack

## Core Technologies
- **Container Platform**: Docker + Kubernetes v1.29+
- **Security Monitoring**: Tetragon (eBPF-based)
- **Traffic Inspection**: MCPSpy (Python/FastAPI)
- **Deployment**: Helm charts, Kustomize
- **Languages**: Python 3.11, Node.js 18, Shell scripts

## Development Environment
- **IDE**: VS Code with Kiro extension
- **Platform**: macOS (darwin) with zsh shell
- **Container Runtime**: Docker Desktop with Kubernetes

## Build System & Commands

### Project Build Commands
```bash
# Build all components
make build

# Install Tetragon
make install

# Deploy system
make deploy

# Run security tests
make test

# Check system status
make status

# View logs
make logs

# Clean up
make clean
```

### Manual Commands
```bash
# Build MCPSpy image
docker build -t mcpspy:latest ./mcpspy/

# Install Tetragon via Helm
helm install tetragon cilium/tetragon -n security-tools

# Deploy with kubectl
kubectl apply -k deployments/

# Port forward for testing
kubectl port-forward -n mcp-test svc/mcp-server-service 8080:8080
```

## Dependencies
- **MCPSpy**: FastAPI, structlog, pydantic, aiofiles
- **Test Server**: Express.js, axios
- **Kubernetes**: Tetragon, Helm 3.x
- **Monitoring**: Prometheus metrics, structured logging