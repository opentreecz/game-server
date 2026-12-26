# OpenArena

**UDP 27960 · [OpenArena](http://www.openarena.ws/) 0.8.8 · Debian server**

```sh
docker run --rm --init -p 27960:27960/udp \
  -e MAPS="oa_dm1 oa_dm3 oa_dm5" -e MAX_PLAYERS=12 \
  ghcr.io/opentreecz/game-server/openarena:latest
```

In the game console, enter `\connect 127.0.0.1:27960`. Replace the address
with the Docker host's IP for remote play.

## Set up a free-for-all pool

Save this as `openarena/.env`:

```dotenv
SERVER_NAME="OpenArena FFA"
HOST_PORT=27960
MAX_PLAYERS=12
TIME_LIMIT=15
MAPS="oa_dm1 oa_dm3 oa_dm5"
PUBLIC=0
```

From `openarena/`, run `docker compose up -d --build`. Run
`docker compose up -d` again after changing the [settings](configuration.md).

The server picks a random first map, then `g_autonextmap` chooses from
`maps_dm.cfg` after each match. Map names are limited to 19 characters.
Leave `MAPS` empty for `oa_dm1 oa_dm2 oa_dm3 oa_dm4 oa_dm5 oa_rpg3dm2`.
Warmup, call votes and the frag limit are disabled.

To check the active pool:

```sh
docker compose exec openarena cat /home/server/.openarena/baseoa/maps_dm.cfg
```
