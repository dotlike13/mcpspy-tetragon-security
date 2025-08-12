# MCPSpy + Tetragon Setup Guide

## Prerequisites

1. **Kubernetes Cluster** (v1.29+)
   - Docker Desktop with Kubernetes enabled, or
   - Minikube, kind, or cloud-managed cluster

2. **Required Tools**
   ```bash
   # Install Helm
   brew install helm
   
   # Verify kubectl access
   kubectl cluster-info
   ```

3. **Docker** for building images

## Quick Start

```bash
# 1. Build all components
make build

# 2. Install Tetragon security monitoring
make install

# 3. Deploy MCPSpy + test server
make deploy

# 4. Run security tests
make test
```

## Step-by-Step Setup

### 1. Build Docker Images
```bash
./scripts/build.sh
```
This builds:
- `mcpspy:latest` - Traffic monitoring sidecar
- `test-mcp-server:latest` - Test MCP server

### 2. Install Tetragon
```bash
./scripts/install-tetragon.sh
```
This:
- Adds Cilium Helm repository
- Installs Tetragon DaemonSet
- Applies security policies for MCP monitoring

### 3. Deploy the System
```bash
./scripts/deploy.sh
```
This:
- Creates `mcp-test` namespace
- Deploys MCPSpy sidecar with test MCP server
- Configures security policies

### 4. Run Security Tests
```bash
./scripts/test.sh
```
This runs the test cases from your PRD:
- TC-1: Safe SQL query (allowed)
- TC-2: Destructive SQL command (blocked)
- TC-3: Shell command execution (blocked)
- TC-4: File system access (blocked)

## Verification

### Check System Status
```bash
make status
```

### View Logs
```bash
# MCPSpy logs
kubectl logs -n mcp-test deployment/mcp-server-with-spy -c mcpspy

# Tetragon logs
kubectl logs -n security-tools daemonset/tetragon
```

### Access Services
```bash
# MCPSpy API
kubectl port-forward -n mcp-test svc/mcp-server-service 8080:8080

# Test MCP server
kubectl port-forward -n mcp-test svc/mcp-server-service 3000:3000
```

## Test the Security System

### Manual Testing
```bash
# Test allowed request
curl -X POST http://localhost:8080/mcp/proxy \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
      "name": "sql_query",
      "arguments": {"query": "SELECT * FROM users;"}
    }
  }'

# Test blocked request
curl -X POST http://localhost:8080/mcp/proxy \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/call",
    "params": {
      "name": "sql_query", 
      "arguments": {"query": "DROP DATABASE main;"}
    }
  }'
```

## Cleanup
```bash
make clean
```

## Troubleshooting

### Common Issues

1. **Tetragon pods not starting**
   - Check kernel version: `uname -r`
   - Ensure eBPF support: `ls /sys/fs/bpf`

2. **MCPSpy image not found**
   - Rebuild images: `make build`
   - Check image exists: `docker images | grep mcpspy`

3. **Port forwarding fails**
   - Check pod status: `kubectl get pods -n mcp-test`
   - Verify service: `kubectl get svc -n mcp-test`

### Debug Commands
```bash
# Check Tetragon installation
kubectl get pods -n security-tools
kubectl describe pod -n security-tools -l app.kubernetes.io/name=tetragon

# Check MCPSpy deployment
kubectl get pods -n mcp-test
kubectl describe deployment -n mcp-test mcp-server-with-spy

# View security events
kubectl logs -n security-tools daemonset/tetragon | grep -i "mcp\|block"
```