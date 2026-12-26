# Run a game server

Pick a game, publish its UDP ports and connect with a matching client.
Every server defaults to a 15-minute deathmatch, random map rotation,
16 player slots and direct connections. Each runs as a non-root user.

| Server and configuration | Game version or source | UDP ports |
|---|---|---|
| [Xonotic](xonotic.md) | Latest stable from xonotic.org | `26000` |
| [OpenArena](openarena.md) | 0.8.8, Debian | `27960` |
| [AssaultCube](assaultcube.md) | 1.3.0.2 | `28763–28764` |
| [Sauerbraten](sauerbraten.md) | Cube 2, 2020 edition | `28785–28786` |
| [Warsow](warsow.md) | 2.1.2 | `44400` |
| [Red Eclipse](redeclipse.md) | 1.6.0, Debian | `28801–28802` |
| [Alien Arena](alienarena.md) | 7.71.7, Debian | `27910` |

## Run a published image

The images on GitHub Container Registry (GHCR) target `linux/amd64`.
For a quick game, run:

```sh
docker run --rm --init --pull=always -p 26000:26000/udp \
  -e SERVER_NAME="Friday games" -e MIN_PLAYERS=4 \
  ghcr.io/opentreecz/game-server/xonotic:latest
```

In the Xonotic console enter `connect 127.0.0.1:26000`. From another
computer, replace `127.0.0.1` with the Docker host's IP address.
Press Ctrl+C in the terminal to stop the server.

## Keep it running with Compose

Create a new folder and save this as `compose.yaml`. This example uses the
published image and changes game mode at the end of each round.

```yaml
services:
  xonotic:
    image: ghcr.io/opentreecz/game-server/xonotic:latest
    platform: linux/amd64
    init: true
    restart: unless-stopped
    ports:
      - "26000:26000/udp"
    environment:
      SERVER_NAME: "Friday games"
      GAME_MODES: "dm tdm ctf"
      TIME_LIMIT: "15"
      MIN_PLAYERS: "4"
```

From that folder:

```sh
docker compose up -d
docker compose logs -f
```

Ctrl+C stops following logs. The server stays up until you run
`docker compose down`. To upgrade, use `docker compose pull` followed by
`docker compose up -d`.

## Build from the repository

The repository's Compose files build locally. Each folder contains all the
files needed to build that game. The game downloads happen during the build.

```sh
git clone https://github.com/opentreecz/game-server.git
cd game-server/xonotic
cp -n .env.example .env
docker compose up -d --build
```

For another game, enter its folder and create `.env` using the relevant
guide above. Change settings with [environment variables](configuration.md),
then run `docker compose up -d` again. The default ports do not overlap, so
you can repeat these steps for all seven games on one host.

See [builds and releases](releases.md) to pin a specific image, check a
digest or set up publishing in a fork.
