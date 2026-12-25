FROM debian:trixie-slim AS download
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl
WORKDIR /tmp
RUN curl -fsSL --retry 3 https://warsow.net/warsow-2.1.2.tar.gz -o warsow.tar.gz \
    && echo '2c6f05b3ca365557a53013e20a7ecc424869b551c3b0e056d0e3e1c27354c21f  warsow.tar.gz' | sha256sum -c - \
    && tar -xzf warsow.tar.gz warsow-2.1.2/wsw_server.x86_64 warsow-2.1.2/libs/libangelwrap_x86_64.so warsow-2.1.2/basewsw \
    && rm warsow.tar.gz

FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates libcurl4t64 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home server
WORKDIR /opt/warsow
COPY --from=download /tmp/warsow-2.1.2/ ./
COPY --chmod=755 entrypoint.sh /usr/local/bin/
USER server
EXPOSE 44400/udp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
