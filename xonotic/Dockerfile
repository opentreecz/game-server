FROM debian:trixie-slim AS download
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip
WORKDIR /tmp
# A remote ADD lets BuildKit revalidate the stable release page on cached builds.
ADD https://xonotic.org/download/ /tmp/download.html
COPY latest-version.sh download.sh ./
ARG XONOTIC_VERSION
RUN bash download.sh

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
