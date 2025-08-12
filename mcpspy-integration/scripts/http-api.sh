#!/bin/sh
set -e

PORT=8080
LOG_FILE="/var/log/mcpspy/mcpspy.jsonl"
BLOCKED_FILE="/var/log/mcpspy/blocked.jsonl"

echo "Starting HTTP API on port $PORT"

# Simple HTTP server using netcat
while true; do
    echo -e "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nConnection: close\r\n\r\n$(get_response)" | nc -l -p $PORT -q 1
done &

get_response() {
    case "$REQUEST_PATH" in
        "/health")
            echo '{"status":"healthy","timestamp":"'$(date -Iseconds)'"}'
            ;;
        "/metrics")
            total_requests=$(wc -l < "$LOG_FILE" 2>/dev/null || echo 0)
            blocked_requests=$(wc -l < "$BLOCKED_FILE" 2>/dev/null || echo 0)
            echo '{"mcpspy_requests_total":'$total_requests',"mcpspy_blocked_total":'$blocked_requests'}'
            ;;
        "/logs")
            if [ -f "$LOG_FILE" ]; then
                tail -n 100 "$LOG_FILE" | jq -s '.'
            else
                echo '[]'
            fi
            ;;
        "/blocked")
            if [ -f "$BLOCKED_FILE" ]; then
                tail -n 100 "$BLOCKED_FILE" | jq -s '.'
            else
                echo '[]'
            fi
            ;;
        *)
            echo '{"error":"Not found","available_endpoints":["/health","/metrics","/logs","/blocked"]}'
            ;;
    esac
}

# Extract request path from HTTP request
extract_request_path() {
    while IFS= read -r line; do
        if echo "$line" | grep -q "^GET "; then
            REQUEST_PATH=$(echo "$line" | cut -d' ' -f2)
            break
        fi
    done
}