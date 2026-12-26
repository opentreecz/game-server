# Xonotic

**UDP 26000 · Linux amd64 · [Latest stable game release](https://xonotic.org/download/)**

Xonotic can rotate both maps and game modes, including when the server is
empty. The engine changes levels at match end, so the container stays up.

```sh
docker run --rm --init -p 26000:26000/udp \
  -e SERVER_NAME="Friday rotation" -e MIN_PLAYERS=4 \
  -e GAME_MODES="dm tdm ctf" -e TIME_LIMIT=15 \
  ghcr.io/opentreecz/game-server/xonotic:latest
```

Use `connect 127.0.0.1:26000` in the Xonotic console, substituting the host
IP if needed. For a local build, copy `xonotic/.env.example` to `xonotic/.env`
and run `docker compose up -d --build` in `xonotic/`.

## Switch game modes every round

Put the following in `xonotic/.env`:

```dotenv
SERVER_NAME="Friday rotation"
HOST_PORT=26000
MAX_PLAYERS=16
MIN_PLAYERS=4
TIME_LIMIT=15
GAME_MODES="dm tdm ctf"
MAPS=
MAP_SHUFFLE=1
PUBLIC=0
```

The first match is **deathmatch**, the second **team deathmatch**, and
the third **capture the flag**. The fourth starts the cycle again. At each
match end, Xonotic's `sv_hook_gameend` selects the next mode before the
engine chooses its map. There is no player vote or external timer.

An empty `MAPS` lets Xonotic choose compatible maps. This is especially
useful when switching to CTF, which needs maps with flag bases. If you
provide a pool, include suitable maps for every mode. The engine can fall
back to its default pool when no listed map works.

## Cycle through maps in order

To keep deathmatch and cycle **stormkeep → xoylent → afterslime → stormkeep**,
use these values instead:

```dotenv
GAME_MODE=dm
GAME_MODES=
MAPS="stormkeep xoylent afterslime"
MAP_SHUFFLE=0
TIME_LIMIT=15
```

For a random starting map and shuffled rotation from the same pool, set
`MAP_SHUFFLE=1`. For CTF only, set `GAME_MODE=ctf`, clear `GAME_MODES`
and leave `MAPS` empty.

## Xonotic settings

| Variable | Default | Effect |
|---|---|---|
| `GAME_MODE` | `dm` | One of `dm`, `tdm`, `ctf`. |
| `GAME_MODES` | Empty | Space-separated cycle of those modes. Overrides `GAME_MODE` when set. Repeating a mode gives it more rounds. |
| `MAP_SHUFFLE` | `1` | `1` shuffles the map pool; `0` follows the order of eligible maps. |
| `MIN_PLAYERS` | `0` | Fill with bots up to this many players, from 0 to `MAX_PLAYERS`. Humans replace bots as they join. |

See [shared settings](configuration.md) for slots, ports, listing and
match duration. The startup script sets the time limit across modes and
disables frag and capture limits, overtime, warmup and automatic pausing.

## Verify a rotation

From `xonotic/`, temporarily shorten matches to one minute:

```sh
TIME_LIMIT=1 GAME_MODES="dm tdm ctf" MAPS="" docker compose up -d
docker compose logs -f | grep -E 'Starting Xonotic|Game type successfully switched|Switching to map'
```

Allow time for the scoreboard after each minute. Stop following with Ctrl+C,
then run `docker compose up -d` to return to the values in `.env`.

## Check or pin the game version

During a normal build the image reads the stable heading on the official
download page, fetches the matching ZIP and `.sha512` manifest, and verifies
the exact archive before extracting the dedicated binary and game data.
The build fails if it cannot identify a single stable version or verify
the archive. No game download is needed at startup.

```sh
docker compose exec xonotic cat /opt/xonotic/VERSION
```

The same value appears at startup and is exported as `XONOTIC_VERSION` for
the server process. To reproduce a particular upstream build, pass a
**build argument** from the repository root, for example:

```sh
docker build --platform linux/amd64 --build-arg XONOTIC_VERSION=0.8.6 \
  -t local/xonotic:0.8.6 ./xonotic
```

The GHCR tag identifies the [seven-image release](releases.md), not the game
version. To run a newer build, [update the image and recreate the server](configuration.md#apply-an-image-update).
