#!/bin/bash
set -e

echo "Running MCPSpy Security Tests..."

# Port forward to access services
echo "Setting up port forwarding..."
kubectl port-forward -n mcp-test svc/mcp-server-service 8080:8080 &
PF_PID=$!

# Wait for port forward to be ready
sleep 5

# Run test client
echo "Running test cases..."
cd test-mcp-server
npm install
node test-client.js

# Cleanup
kill $PF_PID 2>/dev/null || true

echo ""
echo "Test completed!"
echo ""
echo "Check MCPSpy logs:"
echo "kubectl logs -n mcp-test deployment/mcp-server-with-spy -c mcpspy"
echo ""
echo "Check Tetragon events:"
echo "kubectl logs -n security-tools daemonset/tetragon | grep -i mcp"