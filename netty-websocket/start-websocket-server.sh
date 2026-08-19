#!/bin/bash
# start-websocket-server.sh
#
# Terminal 1 of the websocket scenario (see WEBSOCKET-TESTING.md).
# Builds the `websocket` MI project, deploys it to the selected product,
# ensures the [transport.ws] sender is enabled in deployment.toml, and
# starts the server.
#
# Terminal 2: ./start-backend-ws-server.sh
# Terminal 3: ./send-test-request.sh "hello world"

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source select-product.sh

PRODUCT_DIR="$ROOT_DIR/$product"
TOML="$PRODUCT_DIR/conf/deployment.toml"
CARBONAPPS_DIR="$PRODUCT_DIR/repository/deployment/server/carbonapps"

if [ ! -d "$PRODUCT_DIR" ]; then
    echo "Error: product directory '$product' not found in $ROOT_DIR."
    exit 1
fi

# ── 1. Build websocket project ────────────────────────────────────────────
read -r -p "Build websocket project with Maven? [Y/n] (default: y): " BUILD_CONFIRM
if [[ "${BUILD_CONFIRM:-y}" =~ ^[Yy]$ ]]; then
    (cd websocket && mvn clean install -q)
    echo "Build successful: websocket_1.0.0.car"
fi

CAR_FILE="websocket/target/websocket_1.0.0.car"
if [ ! -f "$CAR_FILE" ]; then
    echo "Error: $CAR_FILE not found. Run the build first."
    exit 1
fi

# ── 2. Ensure [transport.ws] sender is enabled ────────────────────────────
if [ ! -f "$TOML" ]; then
    echo "Error: $TOML not found."
    exit 1
fi

if grep -q '^\[transport\.ws\]' "$TOML"; then
    echo "[transport.ws] already present in $TOML"
else
    cat >> "$TOML" <<'EOF'

[transport.ws]
sender.enable = true
sender.outflow_dispatch_sequence = "outDispatchSeq"
sender.outflow_dispatch_fault_sequence = "outDispatchSeq"
EOF
    echo "[transport.ws] appended to $TOML"
fi

# ── 3. Deploy CAR ──────────────────────────────────────────────────────────
rm -f "$CARBONAPPS_DIR"/websocket_*.car
cp "$CAR_FILE" "$CARBONAPPS_DIR/"
echo "Deployed: websocket_1.0.0.car -> $CARBONAPPS_DIR"

# ── 4. Start server ────────────────────────────────────────────────────────
echo "Starting $product ..."
if [ "$product" = "wso2ei-6.6.0" ]; then
    sh "$PRODUCT_DIR"/bin/integrator.sh
else
    sh "$PRODUCT_DIR"/bin/micro-integrator.sh
fi
