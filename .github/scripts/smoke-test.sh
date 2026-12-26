#!/bin/bash
set -euo pipefail

image=${1:?Provide an image to test}
ports=$(docker image inspect --format '{{json .Config.ExposedPorts}}' "$image" |
    jq -er 'keys[] | select(endswith("/udp")) | split("/")[0]')
container=$(docker run --init --detach "$image")
trap 'docker rm -f "$container" >/dev/null' EXIT

# Check the actual server sockets, including the query port for paired games.
for attempt in {1..30}; do
    sockets=$(docker exec "$container" cat /proc/net/udp /proc/net/udp6) || break
    for port in $ports; do
        if ! grep -qE "^[[:space:]]*[0-9]+: [0-9A-F]+:$(printf '%04X' "$port") " <<< "$sockets"; then
            sleep 1
            continue 2
        fi
    done
    echo "$image bound all advertised UDP ports on attempt $attempt"
    exit 0
done
docker logs "$container" >&2
exit 1
