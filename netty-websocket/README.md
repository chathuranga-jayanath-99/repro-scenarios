# netty-websocket

Verifies that HTTP-to-WebSocket bridging via WSO2 MI's Netty-based `ws`
transport sender works correctly — useful as a quick regression check after
bumping/patching Netty jars in a MI distribution.

## Scenario

`websocketProxy1` (in the `websocket` MI project) accepts a plain HTTP POST,
relays the body over a WebSocket connection to a backend, and immediately
responds `202 Accepted` (fire-and-forget). Any reply the backend sends back
over that same WebSocket connection is logged by `outDispatchSeq`.

```
curl (HTTP POST) -> websocketProxy1 -> ws://localhost:8082/websocket -> backend
```

## Prerequisites

- A WSO2 MI distribution (or EI 6.6.0) — download and unzip it into **this
  directory**, next to `select-product.sh`, keeping the default folder name
  (e.g. `wso2mi-4.5.0`, `wso2mi-4.6.0`, `wso2ei-6.6.0`). `select-product.sh`
  looks for one of these names alongside the scripts.
- JDK 11+ and Maven, for building the `websocket` project.
- Node.js (any recent LTS) — used to run the mock WebSocket backend in
  [backend-ws-server/](backend-ws-server/).

## Quickstart

Three terminals, from the **repo root** (one level up), via the `repro`
command:

```
# Terminal 1 — build + deploy + start MI, enabling the [transport.ws] sender
./repro netty-websocket start

# Terminal 2 — mock backend that WebsocketEp forwards to
./repro netty-websocket backend

# Terminal 3 — send the test request
./repro netty-websocket test "hello world"
```

Or run the scripts directly from this directory instead — `repro` is just a
thin wrapper around them:

```
./start-websocket-server.sh
./start-backend-ws-server.sh
./send-test-request.sh "hello world"
```

`start-websocket-server.sh` prompts you to pick a product/version (matching
whichever distribution you unzipped), builds the `websocket` project with
Maven, patches `conf/deployment.toml` to enable the `[transport.ws]` sender
if it isn't already, deploys the CAR, and starts the server. Wait for
`WSO2 Micro Integrator started` (or `Starting Integrator`, for EI) in
`repository/logs/wso2carbon.log` before moving to terminal 2.

## One-time setup (manual alternative)

If you'd rather drive it by hand instead of `start-websocket-server.sh`:

The `[transport.ws]` sender is **disabled by default** in MI. Without
enabling it, the outbound call to `WebsocketEp` fails with:

```
AxisFault: The system cannot infer the transport information from the ws://... URL.
```

Add this to the server's `conf/deployment.toml`:

```toml
[transport.ws]
sender.enable = true
sender.outflow_dispatch_sequence = "outDispatchSeq"
sender.outflow_dispatch_fault_sequence = "outDispatchSeq"
```

Restart the server after editing `deployment.toml` for it to take effect.
Confirm it applied:

```
grep 'name="ws"' <MI_HOME>/conf/axis2/axis2.xml
# should show: WebsocketTransportSender
```

Then:

1. **Build** the `websocket` project:
   ```
   cd websocket && mvn clean install
   ```
   Produces `target/websocket_1.0.0.car`.

2. **Deploy and start MI** — either use the VS Code MI extension's **Run**
   button, or manually:
   ```
   cp websocket/target/websocket_1.0.0.car <MI_HOME>/repository/deployment/server/carbonapps/
   <MI_HOME>/bin/micro-integrator.sh
   ```
   Wait for `WSO2 Micro Integrator started` in `repository/logs/wso2carbon.log`.

3. **Start the mock backend** (stands in for the real WebSocket backend at
   `ws://localhost:8082/websocket`):
   ```
   ./start-backend-ws-server.sh
   ```
   Leave it running in its own terminal — it logs every message received.

4. **Send a test request**:
   ```
   ./send-test-request.sh "hello world"
   ```

## Expected result

- `send-test-request.sh` prints `HTTP/1.1 202 Accepted`.
- The `start-backend-ws-server.sh` terminal shows:
  ```
  [backend] client connected
  [backend] received: hello world
  [backend] sent: echo: hello world
  ```
- `repository/logs/wso2carbon.log` shows a log-mediator entry from
  `outDispatchSeq` for the echoed reply.

## If it doesn't work

- **No `202`, connection refused** → MI isn't running or isn't listening on
  port 8290 yet — check `wso2carbon.log`.
- **`202` returned but nothing in the backend log** → the WebSocket call
  from MI to the backend never happened. Check `wso2carbon.log` for
  `AxisFault: ... cannot infer the transport information from the ws://...`
  — this means `[transport.ws] sender.enable` reverted to `false` (common
  after copying in a fresh/updated MI distribution). Re-apply the one-time
  setup above and restart.
- **`EADDRINUSE` on port 8082** → a previous instance of
  `start-backend-ws-server.sh` is still running; find and kill it:
  ```
  lsof -iTCP:8082 -sTCP:LISTEN -P
  kill <pid>
  ```
