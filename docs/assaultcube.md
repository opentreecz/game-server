# AssaultCube

**UDP 28763–28764 · [AssaultCube](https://assault.cubers.net/) 1.3.0.2 · Linux amd64**

```sh
docker run --rm --init -p 28763-28764:28763-28764/udp \
  -e MAX_PLAYERS=12 -e MAPS="ac_desert ac_shine ac_snow" \
  ghcr.io/opentreecz/game-server/assaultcube:latest
```

Use `/connect 127.0.0.1 28763` in the game, replacing the IP for remote
play. Keep `28764/udp` open for queries. The first map is selected when a
player joins.

## Configure a LAN match

Save this as `assaultcube/.env`:

```dotenv
SERVER_NAME="AssaultCube LAN"
HOST_PORTS=28763-28764
MAX_PLAYERS=12
TIME_LIMIT=15
MAPS="ac_desert ac_shine ac_snow"
PUBLIC=0
SERVER_KEY=
```

Run `docker compose up -d --build` in `assaultcube/`. This server supports
**1–16** slots. Use lowercase official map names without `.cgz`. A missing
map stops startup. The engine randomly chooses eligible deathmatch maps and
gives recently played maps a lower priority.

The default pool is `ac_desert ac_douze ac_shine ac_snow ac_power ac_urban ac_complex`.
Inspect the generated rules with `docker compose exec assaultcube cat config/maprot.cfg`.

## Request a public listing

Set `PUBLIC=1` and put your server's private **64-character hexadecimal**
key in `SERVER_KEY` in the local `.env`. Leave the key out of Git and
shared logs. Run `docker compose up -d` to apply the change. The entrypoint
rejects an empty or malformed key when public registration is requested.
See [network settings](configuration.md#connect-across-a-network) for forwarding both ports.
