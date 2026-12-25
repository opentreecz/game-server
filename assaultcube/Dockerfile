FROM debian:trixie-slim AS download
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl bzip2
WORKDIR /tmp
RUN curl -fsSL --retry 3 https://github.com/assaultcube/AC/releases/download/v1.3.0.2/AssaultCube_v1.3.0.2_LockdownEdition_RC1.tar.bz2 -o ac.tar.bz2 \
    && echo '9b3118e7929253f0114fa06cad8310faab646d177b4660406011152f34086b55  ac.tar.bz2' | sha256sum -c - \
    && mkdir server \
    && tar -xjf ac.tar.bz2 -C server ./bin_unix/linux_64_server ./config ./packages/maps/official ./packages/maps/servermaps \
    && rm ac.tar.bz2

FROM debian:trixie-slim
RUN useradd --create-home server
WORKDIR /home/server
COPY --from=download --chown=server:server /tmp/server/ ./
COPY --chmod=755 entrypoint.sh /usr/local/bin/
USER server
RUN mkdir -p logs/debug
EXPOSE 28763/udp 28764/udp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
