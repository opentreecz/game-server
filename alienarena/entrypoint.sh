#!/bin/bash
set -euo pipefail

SERVER_NAME=${SERVER_NAME:-Alien Arena}
MAX_PLAYERS=${MAX_PLAYERS:-16}
TIME_LIMIT=${TIME_LIMIT:-15}
MAPS=${MAPS:-dm-deathray dm-dynamo dm-turbo dm-bloodfactory dm-wasteland dm-extermination}
PUBLIC=${PUBLIC:-0}

fail() { echo "$1" >&2; exit 1; }
unsafe='[[:cntrl:]"$;\\]'
[[ ! $SERVER_NAME =~ $unsafe ]] || fail "Invalid SERVER_NAME"
[[ $MAX_PLAYERS =~ ^[1-9][0-9]?$ && $MAX_PLAYERS -le 64 ]] || fail "MAX_PLAYERS must be 1-64"
[[ $TIME_LIMIT =~ ^[1-9][0-9]?$ ]] || fail "TIME_LIMIT must be 1-99 minutes"
[[ $MAPS =~ ^[a-zA-Z0-9_-]+(\ [a-zA-Z0-9_-]+)*$ ]] || fail "Use space-separated map names in MAPS"
[[ $PUBLIC =~ ^[01]$ ]] || fail "PUBLIC must be 0 or 1"

# Alien Arena follows sv_maplist in order, wrapping back to the first map.
read -ra maps <<< "$MAPS"
for map in "${maps[@]}"; do
    [[ -f /usr/share/games/alien-arena/data1/maps/$map.bsp ]] || fail "Unknown map: $map"
done
rotation=$(shuf -e -- "${maps[@]}" | paste -sd ' ')
config="$HOME/.local/share/cor-games/arena"
mkdir -p "$config"
master=""
if [[ $PUBLIC == 1 ]]; then
    master="setmaster master.corservers.com master2.corservers.com"
fi
cat > "$config/rotation.cfg" <<EOF
set sys_ansicolor 0
set hostname "$SERVER_NAME"
set sv_public $PUBLIC
$master
set maxclients $MAX_PLAYERS
set timelimit $TIME_LIMIT
set fraglimit 0
set warmuptime 0
set g_mapvote 0
set g_callvote 0
set sv_maplist "$rotation"
map ${rotation%% *}
EOF

# This dedicated binary exits unless stdin, stdout and stderr are terminals.
exec script -qec 'exec /usr/games/alien-arena-server +exec rotation.cfg' /dev/null
