FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends redeclipse-server \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home server
COPY --chmod=755 entrypoint.sh /usr/local/bin/
USER server
EXPOSE 28801/udp 28802/udp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
