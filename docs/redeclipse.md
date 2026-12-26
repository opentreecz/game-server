# Red Eclipse

**UDP 28801–28802 · [Red Eclipse](https://redeclipse.net/) 1.6.0 · Debian server**

Use a **1.6-compatible client**. A client from a different major release
may reject the connection even when both UDP ports are reachable.

```sh
docker run --rm --init -p 28801-28802:28801-28802/udp \
  -e MAPS="bath canyon tower" -e TIME_LIMIT=15 \
  ghcr.io/opentreecz/game-server/redeclipse:latest
```

Connect directly to the Docker host on port `28801` (for example,
`/connect 127.0.0.1 28801`). Publish `28802/udp` for queries.

## Select maps

Save this as `redeclipse/.env`:

```dotenv
SERVER_NAME="Red Eclipse classic"
HOST_PORTS=28801-28802
MAX_PLAYERS=16
TIME_LIMIT=15
MAPS="bath canyon tower"
PUBLIC=0
```

Run `docker compose up -d --build` in `redeclipse/`. The server rotates
maps randomly while keeping the mode and mutators fixed. Point limits,
overtime and map voting are disabled.

The default pool is `affluence bath biolytic campgrounds canyon darkness ghost mist tower`.
A map must be present in the image. List installed files with:

```sh
docker compose exec redeclipse ls /usr/share/games/redeclipse/data/maps
```

Use the names without `.mpz` in `MAPS`. Run `docker compose up -d` to
apply [changes](configuration.md).
