#!/bin/sh
set -e

OUTPUT_FILE="$1"
BLOCKED_PATTERNS="/app/config/blocked-patterns.txt"

echo "Policy processor monitoring: $OUTPUT_FILE"

# Create blocked patterns file if it doesn't exist
if [ ! -f "$BLOCKED_PATTERNS" ]; then
    cat > "$BLOCKED_PATTERNS" << EOF
DROP DATABASE
DELETE FROM
TRUNCATE
rm -rf
/bin/bash
/bin/sh
curl
wget
cat /etc/passwd
cat /etc/shadow
EOF
fi

# Monitor MCPSpy output and apply policies
tail -f "$OUTPUT_FILE" | while IFS= read -r line; do
    # Extract method and params from JSON
    method=$(echo "$line" | jq -r '.method // empty' 2>/dev/null || echo "")
    params=$(echo "$line" | jq -r '.params // empty' 2>/dev/null || echo "")
    
    if [ -n "$method" ] || [ -n "$params" ]; then
        # Check against blocked patterns
        while IFS= read -r pattern; do
            if echo "$line" | grep -qi "$pattern"; then
                timestamp=$(date -Iseconds)
                echo "[$timestamp] BLOCKED: Pattern '$pattern' detected in MCP message"
                echo "$line" | jq -c '. + {"action": "blocked", "reason": "Pattern blocked: '"$pattern"'", "timestamp": "'"$timestamp"'"}' >> /var/log/mcpspy/blocked.jsonl
                
                # Send alert (webhook, Slack, etc.)
                if [ -n "$ALERT_WEBHOOK_URL" ]; then
                    curl -X POST "$ALERT_WEBHOOK_URL" \
                        -H "Content-Type: application/json" \
                        -d "{\"text\":\"MCPSpy Alert: Blocked pattern '$pattern' in MCP communication\"}" \
                        2>/dev/null || true
                fi
                break
            fi
        done < "$BLOCKED_PATTERNS"
    fi
done