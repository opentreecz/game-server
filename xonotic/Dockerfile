FROM debian:trixie-slim AS download
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip
WORKDIR /tmp
RUN curl -fSL --retry 3 https://dl.xonotic.org/xonotic-0.8.6.zip -o xonotic.zip \
    && echo 'cb39879e96f19abb2877588c2d50c5d3e64dd68153bec3dd1bebedf4d765e506afa419c28381d7005aed664cb1a042571c132b5b319e4308cab67745d996c2a6  xonotic.zip' | sha512sum -c - \
    && unzip -q xonotic.zip Xonotic/xonotic-linux64-dedicated 'Xonotic/data/*.pk3' -x '*-music.pk3' \
    && rm xonotic.zip

FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates libcurl4t64 libgmp10 zlib1g \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home server
WORKDIR /opt/xonotic
COPY --from=download /tmp/Xonotic/ ./
COPY --chmod=755 entrypoint.sh /usr/local/bin/
USER server
EXPOSE 26000/udp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
