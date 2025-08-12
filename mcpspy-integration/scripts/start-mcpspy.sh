#!/bin/sh
set -e

echo "Starting MCPSpy with Tetragon integration..."

# Configuration
OUTPUT_FILE="/var/log/mcpspy/mcpspy.jsonl"
POLICY_FILE="/app/config/tetragon-policies.yaml"

# Create log directory
mkdir -p /var/log/mcpspy

# Start MCPSpy in background with JSONL output
echo "Starting MCPSpy monitoring..."
mcpspy -o "$OUTPUT_FILE" &
MCPSPY_PID=$!

# Start policy processor that reads MCPSpy output and applies Tetragon policies
echo "Starting policy processor..."
./scripts/policy-processor.sh "$OUTPUT_FILE" &
PROCESSOR_PID=$!

# Start HTTP API for health checks and metrics
echo "Starting HTTP API..."
./scripts/http-api.sh &
API_PID=$!

# Wait for any process to exit
wait -n

# Cleanup
echo "Shutting down..."
kill $MCPSPY_PID $PROCESSOR_PID $API_PID 2>/dev/null || true
exit 0