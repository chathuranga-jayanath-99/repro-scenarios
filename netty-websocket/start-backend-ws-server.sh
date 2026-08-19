#!/bin/sh
# Starts the mock WebSocket backend that the "websocket" MI project's
# WebsocketEp endpoint (ws://localhost:8082/websocket) forwards to.
cd "$(dirname "$0")/backend-ws-server" || exit 1

if [ ! -d node_modules ]; then
    npm install
fi

node server.js
