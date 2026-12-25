FROM debian:trixie-slim
RUN sed -i 's/^Components: main$/Components: main contrib non-free/' /etc/apt/sources.list.d/debian.sources \
    && apt-get update \
    && apt-get install -y --no-install-recommends alien-arena-server \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home server
COPY --chmod=755 entrypoint.sh /usr/local/bin/
USER server
EXPOSE 27910/udp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
