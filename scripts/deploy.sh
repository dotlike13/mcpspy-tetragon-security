#!/bin/bash
set -e

echo "Deploying MCPSpy + MCP Test Server..."

# Create namespaces
kubectl apply -f deployments/namespace.yaml

# Deploy MCPSpy with test MCP server
kubectl apply -f deployments/mcpspy-deployment.yaml

echo "Waiting for deployment to be ready..."
kubectl wait --for=condition=available deployment/mcp-server-with-spy -n mcp-test --timeout=300s

echo "Deployment completed!"
echo ""
echo "Service endpoints:"
echo "MCP Server: kubectl port-forward -n mcp-test svc/mcp-server-service 3000:3000"
echo "MCPSpy: kubectl port-forward -n mcp-test svc/mcp-server-service 8080:8080"
echo ""
echo "Check status:"
echo "kubectl get pods -n mcp-test"
echo "kubectl logs -n mcp-test deployment/mcp-server-with-spy -c mcpspy"