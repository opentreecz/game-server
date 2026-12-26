# OpenTree game servers

Run any of seven dedicated game servers with Docker. Each has its own Linux
amd64 image, `Dockerfile`, `compose.yaml` and non-root startup script.
Defaults: **15-minute deathmatches, random map rotation, 16 slots and no
master-server listing**. All seven can run on one host.

[Setup guides](docs/index.md) · [GitHub Pages](https://opentreecz.github.io/game-server/) ·
[Releases](https://github.com/opentreecz/game-server/releases) ·
[Daily builds](https://github.com/opentreecz/game-server/actions/workflows/images.yml)

## Start Xonotic

With Docker installed, run the latest release in the foreground:

```sh
docker run --rm --init --pull=always -p 26000:26000/udp \
  -e SERVER_NAME="Friday games" -e MIN_PLAYERS=4 \
  -e GAME_MODES="dm tdm ctf" ghcr.io/opentreecz/game-server/xonotic:latest
```

In the Xonotic console enter `connect 127.0.0.1:26000`, or replace `127.0.0.1`
with the Docker host's address. Bots fill up to four slots. Every match
advances the mode and picks a compatible map. Press Ctrl+C to stop.

## Choose a server

Click a game for its configuration, map pool and connection instructions.
Use the first UDP port to play and publish both ports when a pair is shown.

| Setup guide | GHCR image (append `:latest` or a release tag) | UDP | Example `MAPS` |
|---|---|---|---|
| [Xonotic](docs/xonotic.md) | `ghcr.io/opentreecz/game-server/xonotic` | 26000 | `stormkeep xoylent afterslime` |
| [OpenArena](docs/openarena.md) | `ghcr.io/opentreecz/game-server/openarena` | 27960 | `oa_dm1 oa_dm3 oa_dm5` |
| [AssaultCube](docs/assaultcube.md) | `ghcr.io/opentreecz/game-server/assaultcube` | 28763–28764 | `ac_desert ac_shine ac_snow` |
| [Sauerbraten](docs/sauerbraten.md) | `ghcr.io/opentreecz/game-server/sauerbraten` | 28785–28786 | `complex douze turbine` |
| [Warsow](docs/warsow.md) | `ghcr.io/opentreecz/game-server/warsow` | 44400 | `wdm1 wdm2 wdm4` |
| [Red Eclipse](docs/redeclipse.md) | `ghcr.io/opentreecz/game-server/redeclipse` | 28801–28802 | `bath canyon tower` |
| [Alien Arena](docs/alienarena.md) | `ghcr.io/opentreecz/game-server/alienarena` | 27910 | `dm-deathray dm-dynamo dm-turbo` |

## Build from source with Compose

Each folder works on its own. For example:

```sh
git clone https://github.com/opentreecz/game-server.git
cd game-server/xonotic
cp -n .env.example .env
docker compose up -d --build
docker compose logs -f
```

For another game, enter its folder and create `.env` using the example in its
guide. After editing `.env`, use `docker compose up -d` to apply the new
settings. `docker compose down` stops and removes the server.

| Setting | Default | How to use it |
|---|---|---|
| `SERVER_NAME` | Game name | Name displayed to players. |
| `MAX_PLAYERS` | `16` | 1–64 slots; AssaultCube allows 1–16. |
| `TIME_LIMIT` | `15` | 1–99 minutes of play per map. |
| `MAPS` | Game pool | Space-separated map names without extensions. |
| `PUBLIC` | `0` | `1` requests a master-server listing. Direct connections work either way. |
| `HOST_PORT` / `HOST_PORTS` | Table above | Compose host port or consecutive range, e.g. `30000-30001`. |
| `MIN_PLAYERS` / `BOTS` | `0` | Xonotic's minimum player count / Warsow's fixed bot count. |
| `SERVER_KEY` | Empty | AssaultCube requires a private 64-character hexadecimal key for `PUBLIC=1`. |

## Rotate Xonotic modes or maps

For automatic **deathmatch → team deathmatch → capture the flag → repeat**,
set these values in `xonotic/.env`. `GAME_MODES` takes precedence over
`GAME_MODE`. Leave `MAPS` empty to let the engine select maps for each mode.

```dotenv
GAME_MODES="dm tdm ctf"
MAPS=
MAP_SHUFFLE=1
TIME_LIMIT=15
```

For **three maps in order** with the same game mode, use this instead:

```dotenv
GAME_MODE=dm
GAME_MODES=
MAPS="stormkeep xoylent afterslime"
MAP_SHUFFLE=0
TIME_LIMIT=15
```

Set `MAP_SHUFFLE=1` to shuffle the pool. See the [Xonotic guide](docs/xonotic.md)
for one-minute tests and checking the installed game version.

## Updates and releases

[GitHub Actions](.github/workflows/images.yml) rebuilds every image at **03:17 UTC
daily**, on pushes to `main` and on manual runs from `main`. After all seven
servers pass startup checks, it publishes individual `:latest` and `:vX.Y.Z`
images, creates the matching Git tag and lists all pull commands and digests
in the GitHub Release. Pull requests build and test without publishing.

The Xonotic build resolves the [latest stable release](https://xonotic.org/download/),
checks the official SHA-512 checksum and stores the game version in
`/opt/xonotic/VERSION`. The game version is independent of the Git release.
Recreate a running server to switch images.

See [configuration and upgrades](docs/configuration.md) and
[release automation, package visibility and Pages setup](docs/releases.md).
