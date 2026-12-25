# Game servers

Each directory is an independent Docker build context with a `Dockerfile`,
`compose.yaml` and startup script. The default is **15 minutes of deathmatch
per map**, with a random starting map and automatic rotation. The servers run
as non-root users. Game files are downloaded when the image is built.

## Start Xonotic

From the repository root, with Docker and the Compose plugin installed:

```sh
cd xonotic
docker compose up -d --build
docker compose logs -f
```

In the Xonotic console, enter `connect SERVER_IP:26000`, replacing `SERVER_IP`
with the Docker host's address. Use `127.0.0.1` if playing on that host.
Stop the server with `docker compose down`.

To customize it, copy `xonotic/.env.example` to `xonotic/.env`, edit the
values and run `docker compose up -d` again from `xonotic/`. Settings are
read at startup and do not require rebuilding the image.

## Other servers

Run the same Compose commands from the corresponding directory. The default
UDP ports are distinct, so all seven can run on one host. Use the first port
in a pair to connect and publish both ports for server queries.

| Directory | Game | UDP ports | Example `MAPS` |
|---|---|---|---|
| [xonotic](xonotic/) | [Xonotic](https://xonotic.org/) 0.8.6 | 26000 | `stormkeep xoylent afterslime` |
| [openarena](openarena/) | [OpenArena](http://www.openarena.ws/) 0.8.8 | 27960 | `oa_dm1 oa_dm3 oa_dm5` |
| [assaultcube](assaultcube/) | [AssaultCube](https://assault.cubers.net/) 1.3.0.2 | 28763–28764 | `ac_desert ac_shine ac_snow` |
| [sauerbraten](sauerbraten/) | [Cube 2: Sauerbraten](http://sauerbraten.org/) 2020 edition | 28785–28786 | `complex douze turbine` |
| [warsow](warsow/) | [Warsow](https://www.warsow.net/) 2.1.2 | 44400 | `wdm1 wdm2 wdm4` |
| [redeclipse](redeclipse/) | [Red Eclipse](https://redeclipse.net/) 1.6.0 | 28801–28802 | `bath canyon tower` |
| [alienarena](alienarena/) | [Alien Arena](https://www.alienarena.org/) 7.71.7 | 27910 | `dm-deathray dm-dynamo dm-turbo` |

Xonotic, AssaultCube and Warsow use the upstream Linux x86-64 binaries.
Their Compose files select `linux/amd64`. Use a matching game client, especially
for Red Eclipse, which uses Debian's 1.6 server.

To build and run a single image without Compose, for example from the repo root:

```sh
docker build -t local/xonotic ./xonotic
docker run --rm --init -p 26000:26000/udp \
  -e SERVER_NAME="Friday games" -e TIME_LIMIT=15 \
  -e MAPS="stormkeep xoylent afterslime" local/xonotic
```

## Environment variables

Set these in the game's `.env` file or in your shell. Each `compose.yaml`
shows the available settings and defaults.

| Variable | Default | Meaning |
|---|---|---|
| `SERVER_NAME` | Game name | Name shown to players. |
| `MAX_PLAYERS` | `16` | Player slots, 1–64 (1–16 for AssaultCube). |
| `TIME_LIMIT` | `15` | Match length in whole minutes, 1–99. |
| `MAPS` | Game defaults | Space-separated map names without extensions. Use at least two for rotation. |
| `PUBLIC` | `0` | Set to `1` to request listing on the game's master server. Unlisted servers still accept direct connections. |
| `HOST_PORT` or `HOST_PORTS` | See table | Compose port mapping. For paired ports use a consecutive range, e.g. `30000-30001`. |
| `GAME_MODE` | `dm` | Xonotic: `dm`, `tdm` or `ctf`. Choose compatible maps or leave `MAPS` empty for automatic selection. |
| `MIN_PLAYERS` | `0` | Xonotic: fill empty slots with bots up to this player count. |
| `BOTS` | `0` | Warsow: number of bots. |
| `SERVER_KEY` | Empty | AssaultCube: a private 64-digit hexadecimal server key, required for `PUBLIC=1`. |

The timer measures gameplay. An engine can wait for players, break ties or
show a scoreboard between rounds. Xonotic also rotates when empty. AssaultCube
selects its first map when a player joins. Alien Arena plays a shuffled cycle
generated at startup. Sauerbraten builds the Cube 2 dedicated server with a
[small patch](sauerbraten/server.patch) for random maps and a configurable
timer in place of its fixed ten minutes.
