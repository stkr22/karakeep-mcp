#!/usr/bin/env bash
# Starts the image the way the cluster does and lists its tools. Needs no Karakeep server.
set -euo pipefail

image="$1"
url=http://127.0.0.1:8000
id=$(docker run -d --rm --read-only --user 100:101 --cap-drop ALL -p 127.0.0.1:8000:8000 \
  -e KARAKEEP_API_ADDR=http://127.0.0.1:1 -e KARAKEEP_API_KEY=dummy "$image")
trap 'docker logs "$id" || true; docker stop "$id" >/dev/null || true' EXIT

for _ in $(seq 30); do
  curl -fsS "$url/healthz" >/dev/null 2>&1 && break
  sleep 1
done
curl -fsS "$url/healthz"

headers=(-H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream')
session=$(curl -fsS -m 20 -D - -o /dev/null "${headers[@]}" "$url/mcp" -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"smoke-test","version":"1"}}}' \
  | tr -d '\r' | awk 'tolower($1) == "mcp-session-id:" { print $2 }')
headers+=(-H "Mcp-Session-Id: $session")
curl -fsS -m 20 "${headers[@]}" "$url/mcp" -d '{"jsonrpc":"2.0","method":"notifications/initialized"}'
tools=$(curl -fsS -m 20 "${headers[@]}" "$url/mcp" -d '{"jsonrpc":"2.0","id":2,"method":"tools/list"}')

echo "tools: $(grep -oE '"name":"[a-z-]+"' <<<"$tools" | sort -u | cut -d'"' -f4 | paste -sd' ')"
for tool in search-bookmarks get-bookmark-content get-lists; do
  grep -q "\"name\":\"$tool\"" <<<"$tools"
done
