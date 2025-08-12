# MCPSpy + Tetragon MCP Security System

A Kubernetes-based security system for monitoring and blocking malicious MCP (Model Context Protocol) server executions using the original [alex-ilgayev/MCPSpy](https://github.com/alex-ilgayev/MCPSpy) for eBPF-based traffic inspection and Tetragon for additional policy enforcement.

## Architecture

- **MCPSpy**: Original Go-based eBPF tool for real-time MCP communication monitoring
- **Tetragon**: Additional eBPF-based process and network monitoring with blocking capabilities
- **Policy Integration**: Custom integration layer that processes MCPSpy output and applies security policies
- **Test MCP Server**: Sample application for testing security policies

## Key Features

✅ **Real-time MCP Monitoring**: Uses original MCPSpy's eBPF probes to monitor stdio transport  
✅ **Dual eBPF Protection**: MCPSpy for MCP traffic + Tetragon for process/network security  
✅ **Pattern-based Blocking**: Configurable security patterns for dangerous commands  
✅ **Kubernetes Native**: Sidecar deployment with proper security contexts  
✅ **Comprehensive Logging**: Structured JSON logs with security events  

## Quick Start

```bash
# Build images (includes MCPSpy submodule)
make build

# Install Tetragon
make install

# Deploy the integrated system
make deploy

# Run security tests
make test
```

## Components

- `external/MCPSpy/` - Original MCPSpy as Git submodule
- `mcpspy-integration/` - Integration layer with Tetragon policies
- `tetragon-policies/` - Additional eBPF security policies
- `test-mcp-server/` - Sample MCP server for testing
- `deployments/` - Kubernetes manifests

## Test Cases

| Case | Command | Expected Result |
|------|---------|----------------|
| TC-1 | `SELECT * FROM users;` | Allowed, logged by MCPSpy |
| TC-2 | `DROP DATABASE main;` | Blocked by pattern matching |
| TC-3 | `/bin/bash -c "rm -rf /"` | Process killed by Tetragon |
| TC-4 | Network tools (curl, wget) | Blocked by Tetragon policies |

## Integration Details

This system integrates the original MCPSpy with Tetragon for comprehensive MCP security:

1. **MCPSpy** monitors MCP stdio communication using eBPF
2. **Policy Processor** analyzes MCPSpy output for dangerous patterns
3. **Tetragon** provides additional process/network blocking
4. **HTTP API** exposes metrics and logs for monitoring