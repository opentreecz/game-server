#!/bin/bash
set -euo pipefail

SERVER_NAME=${SERVER_NAME:-Sauerbraten}
MAX_PLAYERS=${MAX_PLAYERS:-16}
TIME_LIMIT=${TIME_LIMIT:-15}
MAPS=${MAPS:-complex douze dust2 ot reissen turbine metl3 metl4}
PUBLIC=${PUBLIC:-0}

fail() { echo "$1" >&2; exit 1; }
unsafe='[[:cntrl:]"$;^\\]'
[[ ! $SERVER_NAME =~ $unsafe ]] || fail "Invalid SERVER_NAME"
[[ $MAX_PLAYERS =~ ^[1-9][0-9]?$ && $MAX_PLAYERS -le 64 ]] || fail "MAX_PLAYERS must be 1-64"
[[ $TIME_LIMIT =~ ^[1-9][0-9]?$ ]] || fail "TIME_LIMIT must be 1-99 minutes"
[[ $MAPS =~ ^[a-zA-Z0-9_-]+(\ [a-zA-Z0-9_-]+)*$ ]] || fail "Use space-separated map names in MAPS"
[[ $PUBLIC =~ ^[01]$ ]] || fail "PUBLIC must be 0 or 1"

cat > server-init.cfg <<EOF
serverdesc "$SERVER_NAME"
maxclients $MAX_PLAYERS
publicserver 1
updatemaster $PUBLIC
timelimit $TIME_LIMIT
overtime 0
lockmaprotation 2
maprotation "ffa" "$MAPS"
EOF

exec sauer_server
