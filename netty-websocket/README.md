# Testing the WebSocket scenario

Verifies that the `websocket` MI project still works correctly against the
Netty dependency update — i.e. that HTTP-to-WebSocket bridging via the
Netty-based `ws` transport sender is not broken by the jar swap.

## Scenario

`websocketProxy1` (in the `websocket` MI project) accepts a plain HTTP POST,
relays the body over a WebSocket connection to a backend, and immediately
responds `202 Accepted` (fire-and-forget). Any reply the backend sends back
over that same WebSocket connection is logged by `outDispatchSeq`.

```
curl (HTTP POST) -> websocketProxy1 -> ws://localhost:8082/websocket -> backend
```

## One-time setup

The `[transport.ws]` sender is **disabled by default** in MI. Without
enabling it, the outbound call to `WebsocketEp` fails with:

```
AxisFault: The system cannot infer the transport information from the ws://... URL.
```

Add this to the server's `conf/deployment.toml` (already done for
`wso2mi-4.5.0` in this repo — re-check after copying in a fresh MI
distribution, e.g. when testing a different version):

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

## Steps

1. **Build** the `websocket` project:
   ```
   cd websocket && ./mvnw clean install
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
