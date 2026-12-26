# Alien Arena

**UDP 27910 · [Alien Arena](https://www.alienarena.org/) 7.71.7 · Debian server**

```sh
docker run --rm --init -p 27910:27910/udp \
  -e MAPS="dm-deathray dm-dynamo dm-turbo" \
  ghcr.io/opentreecz/game-server/alienarena:latest
```

In the game console enter `connect 127.0.0.1:27910`, changing the IP to
the Docker host's address when playing remotely.

## Configure a shuffled cycle

Save this as `alienarena/.env`:

```dotenv
SERVER_NAME="Alien Arena LAN"
HOST_PORT=27910
MAX_PLAYERS=16
TIME_LIMIT=15
MAPS="dm-deathray dm-dynamo dm-turbo"
PUBLIC=0
```

In `alienarena/`, run `docker compose up -d --build`. The entrypoint
checks each map against the installed `.bsp` files, shuffles the list at
startup and starts its first map. The server follows that order and wraps
to the start. Restarting shuffles the pool again.

The default pool is `dm-deathray dm-dynamo dm-turbo dm-bloodfactory dm-wasteland dm-extermination`.
To see the order for the running container:

```sh
docker compose exec alienarena cat /home/server/.local/share/cor-games/arena/rotation.cfg
```

The dedicated binary needs a terminal. The entrypoint provides it with
`script`, so `docker compose up -d` works without adding `tty: true`.
Use that same command after changing [settings](configuration.md).
