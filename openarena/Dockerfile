FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends openarena-server \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home server
COPY --chmod=755 entrypoint.sh /usr/local/bin/
USER server
EXPOSE 27960/udp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
