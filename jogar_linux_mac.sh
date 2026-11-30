#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PORT="${1:-8080}"
URL="http://127.0.0.1:${PORT}/"

echo "Iniciando One More Orbit em ${URL} (Ctrl+C para encerrar)..."
if command -v xdg-open >/dev/null 2>&1; then
  (sleep 1 && xdg-open "$URL" >/dev/null 2>&1) &
elif command -v open >/dev/null 2>&1; then
  (sleep 1 && open "$URL") &
fi

python3 -m http.server "$PORT" --bind 127.0.0.1
