#!/bin/bash
set -e

echo "Installing Tetragon..."

# Add Cilium Helm repository
helm repo add cilium https://helm.cilium.io
helm repo update

# Create security-tools namespace
kubectl create namespace security-tools --dry-run=client -o yaml | kubectl apply -f -

# Install Tetragon
helm upgrade --install tetragon cilium/tetragon \
  --namespace security-tools \
  --set tetragon.grpc.enabled=true \
  --set tetragon.grpc.address="0.0.0.0:54321" \
  --set tetragon.prometheus.enabled=true \
  --set tetragon.prometheus.port=2112

echo "Waiting for Tetragon to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=tetragon -n security-tools --timeout=300s

# Apply Tetragon security policies
echo "Applying Tetragon security policies..."
kubectl apply -f tetragon-policies/

echo "Tetragon installation completed!"
echo ""
echo "Verify installation:"
echo "kubectl get pods -n security-tools"
echo "kubectl get tracingpolicies -n security-tools"