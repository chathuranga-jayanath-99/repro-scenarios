# repro-scenarios

Self-contained reproduce setups for WSO2 MI/EI feature and regression testing.
Each subdirectory is one scenario: a mock backend (if needed), a script to
drive the request, and a README describing the expected result.

## Scenarios

- [netty-websocket](netty-websocket/README.md) — verifies HTTP-to-WebSocket
  bridging via the Netty-based `ws` transport sender still works after a
  Netty dependency jar update.

## Conventions

- Each scenario is a flat, runnable folder — no shared code between
  scenarios, so any one of them can be zipped up and handed off on its own.
- Scripts assume the product server (MI/EI) is already running where the
  scenario doesn't explicitly build/deploy/start it itself.
- Product distributions (`wso2mi-*`, `wso2ei-*`) are not stored in this repo
  — point scenario scripts at your own local install.
