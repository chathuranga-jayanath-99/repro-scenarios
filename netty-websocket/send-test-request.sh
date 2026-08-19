#!/bin/sh
# Sends a test HTTP request to the websocketProxy1 proxy, which relays the
# body over a WebSocket connection to the backend (see backend-ws-server/).
#
# Usage:
#   ./send-test-request.sh ["message"] ["proxy url"]

MESSAGE="${1:-hello world}"
URL="${2:-http://localhost:8290/services/websocketProxy1}"

echo "POST $URL"
echo "body: $MESSAGE"
echo

curl -i -X POST "$URL" \
     -H "Content-Type: text/plain" \
     -d "$MESSAGE"

echo
echo
echo "Check the backend-ws-server terminal for the received/echoed message."
