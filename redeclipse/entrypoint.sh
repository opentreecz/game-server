#!/bin/bash
set -euo pipefail

SERVER_NAME=${SERVER_NAME:-Red Eclipse}
MAX_PLAYERS=${MAX_PLAYERS:-16}
TIME_LIMIT=${TIME_LIMIT:-15}
MAPS=${MAPS:-affluence bath biolytic campgrounds canyon darkness ghost mist tower}
PUBLIC=${PUBLIC:-0}

fail() { echo "$1" >&2; exit 1; }
unsafe='[[:cntrl:]"$;^\\]'
[[ ! $SERVER_NAME =~ $unsafe ]] || fail "Invalid SERVER_NAME"
[[ $MAX_PLAYERS =~ ^[1-9][0-9]?$ && $MAX_PLAYERS -le 64 ]] || fail "MAX_PLAYERS must be 1-64"
[[ $TIME_LIMIT =~ ^[1-9][0-9]?$ ]] || fail "TIME_LIMIT must be 1-99 minutes"
[[ $MAPS =~ ^[a-zA-Z0-9_-]+(\ [a-zA-Z0-9_-]+)*$ ]] || fail "Use space-separated map names in MAPS"
[[ $PUBLIC =~ ^[01]$ ]] || fail "PUBLIC must be 0 or 1"

read -ra maps <<< "$MAPS"
for map in "${maps[@]}"; do
    [[ -f /usr/share/games/redeclipse/data/maps/$map.mpz ]] || fail "Unknown map: $map"
done
cat > "$HOME/servinit.cfg" <<EOF
servertype $((1 + 2 * PUBLIC))
sv_serverdesc "$SERVER_NAME"
sv_serverclients $MAX_PLAYERS
sv_defaultmode 2
sv_defaultmuts 2
sv_rotatemode 0
sv_rotatemuts 0
sv_defaultmap ""
sv_mainmaps "$MAPS"
sv_rotatemaps 2
sv_rotatemapsfilter 0
sv_votelocktype 1
sv_votelimit 0
sv_timelimit $TIME_LIMIT
sv_pointlimit 0
sv_overtimeallow 0
EOF

exec /usr/games/redeclipse-server "-h$HOME"
