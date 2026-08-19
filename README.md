# repro-scenarios

Self-contained reproduce setups for WSO2 MI/EI feature and regression testing.
Each subdirectory is one scenario: a mock backend (if needed), a script to
drive the request, and a README describing the expected result.

## Usage

Run scenarios through the `repro` command instead of digging into each
folder's scripts by hand:

```
./repro list                        # list available scenarios
./repro <scenario>                  # list a scenario's commands
./repro <scenario> <command> [..]   # run one, args are passed through

./repro netty-websocket start
./repro netty-websocket backend
./repro netty-websocket test "hello world"
```

Requires [jq](https://jqlang.org/). `repro` itself has no other logic beyond
reading [scenarios.json](scenarios.json) and running the named script — that
manifest is the intended reuse point for a future proper CLI (e.g. an
installable Node/commander build), so it stays a plain command → script →
description mapping.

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
- Adding a scenario: drop its folder in, then add an entry to
  `scenarios.json` describing its commands — no changes to `repro` itself
  are needed.
