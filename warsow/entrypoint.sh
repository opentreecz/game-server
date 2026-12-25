#!/bin/bash
set -euo pipefail

SERVER_NAME=${SERVER_NAME:-Warsow}
MAX_PLAYERS=${MAX_PLAYERS:-16}
TIME_LIMIT=${TIME_LIMIT:-15}
BOTS=${BOTS:-0}
MAPS=${MAPS:-wdm1 wdm2 wdm4 wdm5 wdm6 wdm7 wdm9 wdm10 wdm11 wdm12 wdm13 wdm14 wdm15 wdm16 wdm17 wdm18 wdm19}
PUBLIC=${PUBLIC:-0}

fail() { echo "$1" >&2; exit 1; }
unsafe='[[:cntrl:]"$;\\]'
[[ ! $SERVER_NAME =~ $unsafe ]] || fail "Invalid SERVER_NAME"
[[ $MAX_PLAYERS =~ ^[1-9][0-9]?$ && $MAX_PLAYERS -le 64 ]] || fail "MAX_PLAYERS must be 1-64"
[[ $BOTS =~ ^(0|[1-9][0-9]?)$ && $BOTS -le $MAX_PLAYERS ]] || fail "Invalid BOTS"
[[ $TIME_LIMIT =~ ^[1-9][0-9]?$ ]] || fail "TIME_LIMIT must be 1-99 minutes"
[[ $MAPS =~ ^[a-zA-Z0-9_-]+(\ [a-zA-Z0-9_-]+)*$ ]] || fail "Use space-separated map names in MAPS"
[[ $PUBLIC =~ ^[01]$ ]] || fail "PUBLIC must be 0 or 1"

read -ra maps <<< "$MAPS"
for map in "${maps[@]}"; do
    [[ -f basewsw/map_$map.pk3 ]] || fail "Unknown map: $map"
done
config="$HOME/.local/share/warsow-2.1/basewsw"
mkdir -p "$config/configs/server/gametypes"
cat > "$config/dedicated_autoexec.cfg" <<EOF
set sv_hostname "$SERVER_NAME"
set sv_maxclients $MAX_PLAYERS
set sv_public $PUBLIC
set sv_http 0
set sv_autoupdate 0
set g_gametype dm
set g_numbots $BOTS
set g_vote_allowed 0
set sv_defaultmap "$(shuf -e -n 1 -- "${maps[@]}")"
EOF

# The gametype config runs after dedicated_autoexec.cfg on every map.
cat > "$config/configs/server/gametypes/dm.cfg" <<EOF
set g_maplist "$MAPS"
set g_maprotation 2
set g_scorelimit 0
set g_timelimit $TIME_LIMIT
set g_match_extendedtime 0
set g_warmup_timelimit 0.05
set g_countdown_time 1
set g_maxtimeouts 0
set g_challengers_queue 0
EOF

exec ./wsw_server.x86_64
