# Project Structure

## Root Directory Layout
```
.
├── .kiro/                     # Kiro AI assistant configuration
├── external/                  # External dependencies
│   └── MCPSpy/               # Original alex-ilgayev/MCPSpy (Git submodule)
├── mcpspy-integration/        # MCPSpy integration layer
│   ├── scripts/              # Integration scripts
│   ├── config/               # Security policies and patterns
│   └── Dockerfile            # Container build for integrated system
├── test-mcp-server/           # Test MCP server for security testing
│   ├── server.js              # Main server implementation
│   ├── test-client.js         # Test client for validation
│   ├── package.json           # Node.js dependencies
│   └── Dockerfile             # Container build
├── tetragon-policies/         # Additional eBPF security policies
│   └── mcp-security-policy.yaml
├── deployments/               # Kubernetes manifests
│   ├── namespace.yaml         # Namespace definitions
│   ├── mcpspy-deployment.yaml # MCPSpy + MCP server deployment
│   └── kustomization.yaml     # Kustomize configuration
├── scripts/                   # Build and deployment scripts
│   ├── build.sh               # Docker image builds
│   ├── install-tetragon.sh    # Tetragon installation
│   ├── deploy.sh              # System deployment
│   └── test.sh                # Security test execution
├── .gitmodules                # Git submodule configuration
├── Makefile                   # Build automation
└── README.md                  # Project documentation
```

## Component Architecture

### MCPSpy Integration (`mcpspy-integration/`)
- **Purpose**: Integration layer using original alex-ilgayev/MCPSpy with Tetragon
- **Key Files**:
  - `Dockerfile` - Builds Go-based MCPSpy with integration scripts
  - `scripts/start-mcpspy.sh` - Main startup script
  - `scripts/policy-processor.sh` - Processes MCPSpy output for security patterns
  - `scripts/http-api.sh` - Simple HTTP API for monitoring
  - `config/blocked-patterns.txt` - Security patterns to block
  - `config/tetragon-policies.yaml` - Additional Tetragon policies

### Original MCPSpy (`external/MCPSpy/`)
- **Purpose**: Git submodule of the original Go-based eBPF MCP monitoring tool
- **Capabilities**: Real-time stdio transport monitoring, JSON-RPC 2.0 parsing, eBPF-based traffic capture

### Test MCP Server (`test-mcp-server/`)
- **Purpose**: Mock MCP server for security testing
- **Key Files**:
  - `server.js` - Express.js MCP server implementation
  - `test-client.js` - Automated security test cases

### Tetragon Policies (`tetragon-policies/`)
- **Purpose**: eBPF-based process and network monitoring rules
- **Capabilities**: Process execution blocking, file access control, network restrictions

### Deployment (`deployments/`)
- **Namespace Strategy**: `security-tools` (Tetragon), `mcp-test` (applications)
- **Deployment Pattern**: Sidecar (MCPSpy + MCP server), DaemonSet (Tetragon)

## Development Guidelines

### Code Organization
- Keep security policies in YAML format for readability
- Use structured logging (JSON) for all components
- Implement health checks and metrics endpoints
- Follow container security best practices (non-root users)

### Naming Conventions
- **Containers**: `mcpspy:latest`, `test-mcp-server:latest`
- **Kubernetes Resources**: Use descriptive names with component prefixes
- **Configuration**: Use kebab-case for YAML keys
- **Python**: Follow PEP 8 conventions
- **JavaScript**: Use camelCase for variables, kebab-case for files

### Security Best Practices
- All containers run as non-root users
- Resource limits defined for all containers
- Security policies applied via Tetragon TracingPolicies
- Sensitive data managed via ConfigMaps/Secrets
- Network policies restrict inter-pod communication