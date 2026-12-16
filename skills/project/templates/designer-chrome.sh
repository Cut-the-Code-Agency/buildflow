#!/bin/bash
# A Chrome of its own for this client's Webflow Designer: own profile (the client's Webflow login, separate
# from the user's normal Chrome) and a fixed debug port. The MCP server "chrome-<client>" in .mcp.json talks
# to this Chrome. Does nothing when it already runs. See buildflow references/designer/README.md "Which Chrome".
#
# It runs as "Google Chrome for Testing", not as the user's Google Chrome: macOS sends every clicked link to
# the oldest running copy of an app, so a client Chrome started from Google Chrome.app took over all links
# as soon as the user's own Chrome restarted after it. Chrome for Testing has its own bundle id and is never
# the default browser, so links stay in the user's Chrome. Installed once, shared by all clients.
CLIENT="__CLIENT__"   # lowercase, as in the repo name wf-<client>
PORT=__PORT__         # one port per client (9340, 9341, …), recorded in decisions/site.md
PROFILE="$HOME/.chrome-projecten/$CLIENT"
CFT_DIR="$HOME/.chrome-projecten/.chrome-for-testing"
if curl -s "http://127.0.0.1:$PORT/json/version" > /dev/null; then exit 0; fi
APP=$(find "$CFT_DIR" -maxdepth 5 -name "Google Chrome for Testing.app" 2>/dev/null | sort | tail -1)
if [ -z "$APP" ]; then
  echo "Installing Chrome for Testing (once, for all client Chromes)…" >&2
  npx -y @puppeteer/browsers install chrome@stable --path "$CFT_DIR" > /dev/null || { echo "Chrome for Testing does not install" >&2; exit 1; }
  APP=$(find "$CFT_DIR" -maxdepth 5 -name "Google Chrome for Testing.app" | sort | tail -1)
fi
mkdir -p "$PROFILE"
open -na "$APP" --args --user-data-dir="$PROFILE" --remote-debugging-port=$PORT \
  --no-first-run --no-default-browser-check --window-name="$CLIENT Webflow" "${1:-https://webflow.com/dashboard}"
for i in $(seq 1 30); do curl -s "http://127.0.0.1:$PORT/json/version" > /dev/null && exit 0; sleep 1; done
echo "Chrome profile $CLIENT Webflow does not start" >&2; exit 1
