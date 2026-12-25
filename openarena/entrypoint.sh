#!/bin/bash
set -euo pipefail

SERVER_NAME=${SERVER_NAME:-OpenArena}
MAX_PLAYERS=${MAX_PLAYERS:-16}
TIME_LIMIT=${TIME_LIMIT:-15}
MAPS=${MAPS:-oa_dm1 oa_dm2 oa_dm3 oa_dm4 oa_dm5 oa_rpg3dm2}
PUBLIC=${PUBLIC:-0}

fail() { echo "$1" >&2; exit 1; }
unsafe='[[:cntrl:]"$;\\]'
[[ ! $SERVER_NAME =~ $unsafe ]] || fail "Invalid SERVER_NAME"
[[ $MAX_PLAYERS =~ ^[1-9][0-9]?$ && $MAX_PLAYERS -le 64 ]] || fail "MAX_PLAYERS must be 1-64"
[[ $TIME_LIMIT =~ ^[1-9][0-9]?$ ]] || fail "TIME_LIMIT must be 1-99 minutes"
[[ $MAPS =~ ^[a-zA-Z0-9_-]{1,19}(\ [a-zA-Z0-9_-]{1,19})*$ ]] || fail "Use space-separated map names in MAPS"
[[ $PUBLIC =~ ^[01]$ ]] || fail "PUBLIC must be 0 or 1"

config="$HOME/.openarena/baseoa"
mkdir -p "$config"
# g_autonextmap reads the free-for-all pool at the end of every match.
read -ra maps <<< "$MAPS"
printf '%s\n' "${maps[@]}" > "$config/maps_dm.cfg"
cat > "$config/server.cfg" <<EOF
set sv_hostname "$SERVER_NAME"
set sv_maxclients $MAX_PLAYERS
set g_gametype 0
set g_doWarmup 0
set g_allowVote 0
set fraglimit 0
set timelimit $TIME_LIMIT
set g_autonextmap 1
map $(shuf -n 1 "$config/maps_dm.cfg")
EOF

exec /usr/games/openarena-server +set dedicated "$((1 + PUBLIC))" +exec server.cfg
