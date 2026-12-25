#!/bin/bash
set -euo pipefail

SERVER_NAME=${SERVER_NAME:-AssaultCube}
MAX_PLAYERS=${MAX_PLAYERS:-16}
TIME_LIMIT=${TIME_LIMIT:-15}
MAPS=${MAPS:-ac_desert ac_douze ac_shine ac_snow ac_power ac_urban ac_complex}
PUBLIC=${PUBLIC:-0}

fail() { echo "$1" >&2; exit 1; }
[[ $MAX_PLAYERS =~ ^[1-9][0-9]?$ && $MAX_PLAYERS -le 16 ]] || fail "MAX_PLAYERS must be 1-16"
[[ $TIME_LIMIT =~ ^[1-9][0-9]?$ ]] || fail "TIME_LIMIT must be 1-99 minutes"
[[ $MAPS =~ ^[a-z0-9_-]+(\ [a-z0-9_-]+)*$ ]] || fail "Use space-separated map names in MAPS"
[[ $PUBLIC =~ ^[01]$ ]] || fail "PUBLIC must be 0 or 1"

# AssaultCube 1.3 chooses randomly among eligible maps, penalizing recent ones.
read -ra maps <<< "$MAPS"
{
    echo '* ctf|dm|htf|ktf|lss|osok|pf|surv|tdm|tktf|tlss|tosok|tpf|tsurv manual:1 restrict:9'
    for map in "${maps[@]}"; do
        [[ -f packages/maps/official/$map.cgz ]] || fail "Unknown map: $map"
        echo "$map dm manual:0 time:$TIME_LIMIT mintime:$TIME_LIMIT maxtime:$TIME_LIMIT minplayers:0 maxplayers:0"
    done
} > config/maprot.cfg

args=("-n$SERVER_NAME" "-c$MAX_PLAYERS" -LF5 -LS5)
if [[ $PUBLIC == 1 ]]; then
    [[ ${SERVER_KEY:-} =~ ^[[:xdigit:]]{64}$ ]] || fail "PUBLIC=1 requires a 64-digit hex SERVER_KEY"
    args+=(-m "-Y$SERVER_KEY")
fi
exec ./bin_unix/linux_64_server "${args[@]}"
