# Cube 2: Sauerbraten

**UDP 28785–28786 · [Sauerbraten](http://sauerbraten.org/) 2020 edition**

```sh
docker run --rm --init -p 28785-28786:28785-28786/udp \
  -e MAPS="complex douze turbine" -e TIME_LIMIT=15 \
  ghcr.io/opentreecz/game-server/sauerbraten:latest
```

Enter `/connect 127.0.0.1 28785` in the game, replacing the IP for remote
play. The adjacent UDP port serves status queries.

## Configure free-for-all rounds

Save this as `sauerbraten/.env`:

```dotenv
SERVER_NAME="Cube 2 FFA"
HOST_PORTS=28785-28786
MAX_PLAYERS=16
TIME_LIMIT=15
MAPS="complex douze turbine"
PUBLIC=0
```

Run `docker compose up -d --build` in `sauerbraten/`. The build compiles
Debian's Cube 2 source with a [server patch](https://github.com/opentreecz/game-server/blob/main/sauerbraten/server.patch).
It replaces the fixed ten-minute timer with `TIME_LIMIT` and randomly selects
an eligible map, avoiding an immediate repeat when there are alternatives.
Overtime is disabled.

The default rotation is `complex douze dust2 ot reissen turbine metl3 metl4`.
Use names available on the clients. Check the generated settings with
`docker compose exec sauerbraten cat server-init.cfg`. To change the rotation
or duration, edit `.env` and run `docker compose up -d`. See [shared settings](configuration.md).
