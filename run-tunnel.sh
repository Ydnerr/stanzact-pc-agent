#!/usr/bin/env bash
# Start or stop Stanzact PC Agent together with a Cloudflare Tunnel.
#   ./run-tunnel.sh                  Quick Tunnel (temporary trycloudflare.com URL)
#   ./run-tunnel.sh <tunnel-name>    Named Tunnel (your own domain)
#   ./run-tunnel.sh --stop           Stop the agent and the tunnel
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

PORT="${PORT:-8767}"
PID_FILE="logs/named-tunnel.pid"
LOG_FILE="logs/named-tunnel.log"
mkdir -p logs

stop_named_tunnel() {
    [[ -f "$PID_FILE" ]] || return 0
    local pid
    pid="$(cat "$PID_FILE")"
    # Only kill the PID if it still belongs to cloudflared
    if [[ "$pid" =~ ^[0-9]+$ ]] && ps -p "$pid" -o args= 2>/dev/null | grep -q cloudflared; then
        kill "$pid" || true
    fi
    rm -f "$PID_FILE"
}

case "${1:-}" in
    -h|--help)
        sed -n '2,5p' "${BASH_SOURCE[0]}"
        ;;
    --stop)
        stop_named_tunnel
        # --mode cloudflare makes start.sh stop the Quick Tunnel too
        ./start.sh --mode cloudflare --port "$PORT" --stop
        ;;
    "")
        stop_named_tunnel
        echo "Mode: Quick Tunnel (temporary URL)"
        ./start.sh --mode cloudflare --port "$PORT"
        echo "Public URL is saved in public-url.txt"
        ;;
    -*)
        echo "Unknown option: $1" >&2
        exit 1
        ;;
    *)
        command -v cloudflared >/dev/null || { echo "ERROR: cloudflared not found." >&2; exit 1; }
        stop_named_tunnel
        echo "Mode: Named Tunnel ($1)"
        ./start.sh --mode none --port "$PORT"
        nohup cloudflared tunnel run --url "http://127.0.0.1:$PORT" "$1" > "$LOG_FILE" 2>&1 &
        echo $! > "$PID_FILE"
        sleep 3
        if ! kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
            echo "ERROR: tunnel failed to start. See $LOG_FILE" >&2
            rm -f "$PID_FILE"
            exit 1
        fi
        echo "Tunnel is running in the background. Log: $LOG_FILE"
        ;;
esac
