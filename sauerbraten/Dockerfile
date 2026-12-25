FROM debian:trixie-slim AS build
WORKDIR /build
RUN sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/debian.sources \
    && apt-get update \
    && apt-get install -y --no-install-recommends dpkg-dev g++ make libenet-dev zlib1g-dev \
    && apt-get source cube2
# The stock Cube 2 server fixes all matches at ten minutes.
COPY server.patch /build/
RUN cd cube2-*/ \
    && patch -p1 < ../server.patch \
    && make -j2 server \
    && install -s sauer_server /usr/local/bin/sauer_server

FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends libenet7 zlib1g \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home server
COPY --from=build /usr/local/bin/sauer_server /usr/local/bin/
COPY --chmod=755 entrypoint.sh /usr/local/bin/
USER server
WORKDIR /home/server
EXPOSE 28785/udp 28786/udp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
