# Configure a server

The entrypoint reads environment variables at startup and prepares the
game's native configuration. Make changes in the game's `.env` or Compose
file. Edits to generated files inside a container are lost on recreation.

## Apply a setting

With the repository's `compose.yaml`, create `.env` **in the same directory**
and put one setting on each line. For example, in `openarena/.env`:

```dotenv
SERVER_NAME="Thursday arena"
MAX_PLAYERS=12
TIME_LIMIT=10
MAPS="oa_dm1 oa_dm3 oa_dm5"
HOST_PORT=30000
PUBLIC=0
```

Run these commands from `openarena/`:

```sh
docker compose config --quiet
docker compose up -d
docker compose ps
docker compose logs --tail 40
```

Players connect to UDP `30000` on the host. Compose maps that to `27960`
inside the container. `docker compose restart` alone reuses the old
environment. An exported shell variable overrides the same key in `.env`.

If you wrote your own Compose file with `image:`, put the game settings in
`environment:` or specify `env_file: .env`. With `docker run`, pass `-e`
for each setting and map the ports with `-p`.

## Settings shared by every game

| Variable | Default | Accepted values |
|---|---|---|
| `SERVER_NAME` | Game name | A short display name. Quote spaces in Compose `.env` files. Avoid control characters, quotes, `$`, `;`, `^` and backslashes. |
| `MAX_PLAYERS` | `16` | Whole numbers 1–64; AssaultCube caps this at 16. |
| `TIME_LIMIT` | `15` | Whole minutes from 1 to 99. The engine may wait for players or show a scoreboard between rounds. |
| `MAPS` | Game-specific pool | Names separated by single spaces, with no paths, commas or extensions. Use at least two for rotation. |
| `PUBLIC` | `0` | `1` requests registration with the game's master server. `0` permits direct connections without advertising the server. |
| `HOST_PORT` | Game port | Host-side UDP port for Xonotic, OpenArena, Warsow or Alien Arena. Used by the repository's Compose files. |
| `HOST_PORTS` | Game port pair | Consecutive host ports for AssaultCube, Sauerbraten or Red Eclipse, e.g. `30000-30001`. |

[Xonotic](xonotic.md) adds `GAME_MODE`, `GAME_MODES`, `MAP_SHUFFLE`
and `MIN_PLAYERS`. [Warsow](warsow.md) adds `BOTS`.
[AssaultCube](assaultcube.md) requires `SERVER_KEY` for public listing.

## Connect across a network

- On the Docker host, use `127.0.0.1`. On a LAN, use the host's LAN IP.
- For internet play, allow the chosen **UDP** ports through the host firewall.
  If the host is behind NAT, forward those ports to it. Use both ports for
  games with a separate query port. Connect to the first one.
- A master-server listing does not open firewall ports. Conversely,
  `PUBLIC=0` is not an access restriction. For local-only testing, use a
  loopback binding such as `-p 127.0.0.1:26000:26000/udp`.
- Use matching client and server versions. Check the game guide for the
  edition, especially for Red Eclipse.

## Apply an image update

For Compose with a GHCR `image:`, select a tag in `compose.yaml` and run:

```sh
docker compose pull
docker compose up -d
```

For the repository's `build: .` configuration, update the checkout, then
run the following in the game directory to refresh the base and game files:

```sh
docker compose build --pull --no-cache
docker compose up -d
```

The server restarts during recreation, so schedule updates between matches.
To roll back a published image, select a previous [release tag](releases.md)
and repeat the pull and recreation.

## Troubleshooting

| Symptom | Check |
|---|---|
| Container keeps restarting | Check `docker compose logs --tail 50` for the first validation error. Check integer ranges, map spelling and the server key if applicable. |
| Port already allocated | Use a different `HOST_PORT` or `HOST_PORTS` and connect to the new host port. |
| Server runs but clients time out | Verify `docker compose ps` shows `/udp`, test from the host, then check firewall rules and NAT. |
| Changes appear to be ignored | Run `docker compose up -d --force-recreate` in the correct folder. Check exported shell settings. |
| Pull returns `denied` or `unauthorized` | Verify the release and [GHCR visibility](releases.md#first-time-setup). You can also build from the game's folder. |
