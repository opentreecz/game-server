# Warsow

**UDP 44400 · [Warsow](https://warsow.net/) 2.1.2 · Linux amd64**

```sh
docker run --rm --init -p 44400:44400/udp \
  -e BOTS=3 -e MAPS="wdm1 wdm2 wdm4" \
  ghcr.io/opentreecz/game-server/warsow:latest
```

In the game console enter `connect 127.0.0.1:44400`. Use the Docker
host's IP for remote play.

## Start with bots

Save this as `warsow/.env`:

```dotenv
SERVER_NAME="Warsow practice"
HOST_PORT=44400
MAX_PLAYERS=12
BOTS=3
TIME_LIMIT=15
MAPS="wdm1 wdm2 wdm4"
PUBLIC=0
```

From `warsow/`, run `docker compose up -d --build`. `BOTS` is the number
of bots, from `0` (default) to `MAX_PLAYERS`. Set it to `0` for human
players only. Apply changes with `docker compose up -d`.

The server checks for `basewsw/map_<name>.pk3`, picks a random first map
and uses random deathmatch rotation. The default pool is `wdm1 wdm2 wdm4
wdm5 wdm6 wdm7 wdm9 wdm10 wdm11 wdm12 wdm13 wdm14 wdm15 wdm16 wdm17 wdm18 wdm19`.

The engine loads `dm.cfg` on every map after its main configuration.
That is where the entrypoint sets the timer, disables the score limit and
sets the map pool. To check it:

```sh
docker compose exec warsow cat /home/server/.local/share/warsow-2.1/basewsw/configs/server/gametypes/dm.cfg
```

For port mapping and listing, see [shared settings](configuration.md).
