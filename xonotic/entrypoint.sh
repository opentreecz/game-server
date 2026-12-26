#!/bin/bash
set -euo pipefail

SERVER_NAME=${SERVER_NAME:-Xonotic}
MAX_PLAYERS=${MAX_PLAYERS:-16}
TIME_LIMIT=${TIME_LIMIT:-15}
MAPS=${MAPS:-}
MIN_PLAYERS=${MIN_PLAYERS:-0}
GAME_MODE=${GAME_MODE:-dm}
GAME_MODES=${GAME_MODES:-$GAME_MODE}
MAP_SHUFFLE=${MAP_SHUFFLE:-1}
PUBLIC=${PUBLIC:-0}

fail() { echo "$1" >&2; exit 1; }
unsafe='[[:cntrl:]"$;\\]'
[[ ! $SERVER_NAME =~ $unsafe ]] || fail "Invalid SERVER_NAME"
[[ $MAX_PLAYERS =~ ^[1-9][0-9]?$ && $MAX_PLAYERS -le 64 ]] || fail "MAX_PLAYERS must be 1-64"
[[ $MIN_PLAYERS =~ ^(0|[1-9][0-9]?)$ && $MIN_PLAYERS -le $MAX_PLAYERS ]] || fail "Invalid MIN_PLAYERS"
[[ $TIME_LIMIT =~ ^[1-9][0-9]?$ ]] || fail "TIME_LIMIT must be 1-99 minutes"
[[ -z $MAPS || $MAPS =~ ^[a-zA-Z0-9_-]+(\ [a-zA-Z0-9_-]+)*$ ]] || fail "Use space-separated map names in MAPS"
[[ $GAME_MODES =~ ^(dm|tdm|ctf)(\ (dm|tdm|ctf))*$ ]] || fail "Use dm, tdm or ctf in GAME_MODE or space-separated GAME_MODES"
[[ $MAP_SHUFFLE =~ ^[01]$ ]] || fail "MAP_SHUFFLE must be 0 or 1"
[[ $PUBLIC =~ ^[01]$ ]] || fail "PUBLIC must be 0 or 1"

read -ra modes <<< "$GAME_MODES"
mkdir -p "$HOME/.xonotic/data"
config="$HOME/.xonotic/data/server.cfg"
cat > "$config" <<EOF
hostname "$SERVER_NAME"
sv_public $PUBLIC
minplayers $MIN_PLAYERS
gametype ${modes[0]}
g_maplist "$MAPS"
g_maplist_shuffle $MAP_SHUFFLE
g_maplist_mostrecent_count 1
g_maplist_votable 0
sv_vote_gametype 0
sv_vote_call 0
timelimit_override $TIME_LIMIT
fraglimit_override 0
capturelimit_override 0
timelimit_overtimes 0
timelimit_suddendeath 0
g_warmup 0
g_start_delay 0
sv_autopause 0
g_playerstats_gamereport_uri ""
EOF

# Xonotic runs this hook before picking the next map. Advance one mode per
# round and wrap around without restarting the server or disconnecting players.
if (( ${#modes[@]} > 1 )); then
    for i in "${!modes[@]}"; do
        next=$(( (i + 1) % ${#modes[@]} ))
        printf 'alias rotate_mode_%d "gametype %s; g_maplist \\"%s\\"; alias sv_hook_gameend rotate_mode_%d"\n' \
            "$i" "${modes[$i]}" "$MAPS" "$next"
    done >> "$config"
    echo 'alias sv_hook_gameend rotate_mode_1' >> "$config"
fi

XONOTIC_VERSION=$(<VERSION)
export XONOTIC_VERSION
echo "Starting Xonotic $XONOTIC_VERSION"
exec ./xonotic-linux64-dedicated +maxplayers "$MAX_PLAYERS" +serverconfig server.cfg
