#!/bin/bash
set -e

echo "Building MCPSpy + Tetragon Security System..."

# Initialize and update git submodules
echo "Updating MCPSpy submodule..."
git submodule update --init --recursive

# Build MCPSpy integration image (using original alex-ilgayev/MCPSpy)
echo "Building MCPSpy integration image..."
docker build -t mcpspy-integration:latest -f mcpspy-integration/Dockerfile .

# Build test MCP server image
echo "Building test MCP server image..."
docker build -t test-mcp-server:latest -f test-mcp-server/Dockerfile ./test-mcp-server/

echo "Build completed successfully!"
echo ""
echo "Images built:"
echo "- mcpspy-integration:latest (Original MCPSpy + Tetragon integration)"
echo "- test-mcp-server:latest (Test MCP server)"
echo ""
echo "Next steps:"
echo "1. Install Tetragon: ./scripts/install-tetragon.sh"
echo "2. Deploy the system: ./scripts/deploy.sh"
echo "3. Run tests: ./scripts/test.sh"