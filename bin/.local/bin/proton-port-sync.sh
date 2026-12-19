#!/usr/bin/env bash
set -u

CONFIG_FILE="$HOME/.config/hayase/settings.json"
GATEWAY="10.2.0.1"
LAST_PORT=""

while true; do
    # Check if VPN interface exists
    if ! ip link show dev proton0 &>/dev/null; then
        sleep 10
        continue
    fi

    # 1. Discover assigned public port
    output=$(natpmpc -a 1 0 udp 60 -g "$GATEWAY" 2>&1)
    port=$(echo "$output" | grep -oP 'Mapped public port \K[0-9]+' | head -n 1)

    if [ -n "$port" ]; then
        # 2. Map both TCP and UDP from the public port to the MATCHING local port
        natpmpc -a "$port" "$port" udp 60 -g "$GATEWAY" &>/dev/null
        natpmpc -a "$port" "$port" tcp 60 -g "$GATEWAY" &>/dev/null

        current_p=""
        if [ -f "$CONFIG_FILE" ]; then
            current_p=$(jq -r '.torrentSettings.torrentPort // empty' "$CONFIG_FILE" 2>/dev/null || true)
        fi

        if [ "$port" != "$LAST_PORT" ] || [ "$port" != "$current_p" ]; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] Active forwarded port: $port"
            LAST_PORT="$port"
            
            # Update Hayase settings.json safely if it exists
            if [ -f "$CONFIG_FILE" ]; then
                tmp_file=$(mktemp)
                if jq --argjson p "$port" '.torrentSettings.torrentPort = $p' "$CONFIG_FILE" > "$tmp_file" 2>/dev/null; then
                    mv "$tmp_file" "$CONFIG_FILE"
                    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Updated Hayase torrentPort to $port"
                else
                    rm -f "$tmp_file"
                fi
            fi
        fi
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Warning: Failed to map port from $GATEWAY"
    fi

    sleep 45
done
