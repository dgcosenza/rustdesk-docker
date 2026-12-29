# syntax=docker/dockerfile:1.7

ARG RUST_BASE=rust:1.100.1-slim-trixie@sha256:391b75c3f92c9be38199a8c5b93a4e05394f1b33e288aac99f327706f918a578
ARG DEBIAN_BASE=debian:13.8-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
ARG RUSTDESK_VERSION=1.1.16
ARG RUST_VERSION=1.100.1

# ---- Stage 1: compile official rustdesk/rustdesk-server (hbbs, hbbr, rustdesk-utils) from source ----
FROM ${RUST_BASE} AS builder

ARG TARGETARCH
ARG RUSTDESK_VERSION
ARG DEBIAN_FRONTEND=noninteractive
WORKDIR /src

RUN expected_arch="${TARGETARCH}"; \
    case "${TARGETARCH}" in \
        386) expected_arch="i386" ;; \
        arm) expected_arch="armhf" ;; \
    esac; \
    actual_arch="$(dpkg --print-architecture)"; \
    if [ -n "${expected_arch}" ] && [ "${actual_arch}" != "${expected_arch}" ]; then \
        echo "ERROR: builder architecture ${actual_arch} does not match TARGETARCH=${TARGETARCH}" >&2; \
        exit 1; \
    fi \
    && apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        git \
        pkg-config \
    && rm -rf /var/lib/apt/lists/* \
    && git clone --depth 1 --branch "${RUSTDESK_VERSION}" --recurse-submodules --shallow-submodules \
        https://github.com/rustdesk/rustdesk-server.git . \
    && cargo build --release --all-features \
    && mkdir -p /out \
    && cp target/release/hbbs target/release/hbbr target/release/rustdesk-utils /out/ \
    && strip /out/hbbs /out/hbbr /out/rustdesk-utils

# ---- Stage 2: hardened, non-root Debian 13 runtime ----
FROM ${DEBIAN_BASE} AS runtime-root

ARG TARGETARCH
ARG RUSTDESK_VERSION
ARG RUST_VERSION
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/rustdesk-docker"
ARG DEBIAN_FRONTEND=noninteractive

RUN expected_arch="${TARGETARCH}"; \
    case "${TARGETARCH}" in \
        386) expected_arch="i386" ;; \
        arm) expected_arch="armhf" ;; \
    esac; \
    actual_arch="$(dpkg --print-architecture)"; \
    if [ -n "${expected_arch}" ] && [ "${actual_arch}" != "${expected_arch}" ]; then \
        echo "ERROR: runtime architecture ${actual_arch} does not match TARGETARCH=${TARGETARCH}" >&2; \
        exit 1; \
    fi \
    && apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        tini \
        tzdata \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 1000 rustdesk \
    && useradd --uid 1000 --gid 1000 --home-dir /data --shell /usr/sbin/nologin --create-home rustdesk \
    && mkdir -p /data \
    && chown -R 1000:1000 /data

COPY --from=builder /out/hbbs /usr/bin/hbbs
COPY --from=builder /out/hbbr /usr/bin/hbbr
COPY --from=builder /out/rustdesk-utils /usr/bin/rustdesk-utils
COPY --chmod=0755 scripts/entrypoint.sh /usr/local/bin/rustdesk-entrypoint
COPY --chmod=0755 scripts/healthcheck.sh /usr/local/bin/rustdesk-healthcheck

# ---- Final stage: flattened rootfs (zero base-upgrade waste in Dive) ----
FROM scratch AS runtime

ARG RUSTDESK_VERSION
ARG RUST_VERSION
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/rustdesk-docker"

# hadolint ignore=DL3067
COPY --from=runtime-root / /

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

ENV TZ=Etc/UTC \
    MODE=both \
    RELAY="" \
    ENCRYPTED_ONLY=0

WORKDIR /data
VOLUME ["/data"]
EXPOSE 21115/tcp 21116/tcp 21116/udp 21117/tcp 21118/tcp 21119/tcp

USER 1000:1000

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD ["/usr/local/bin/rustdesk-healthcheck"]

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/rustdesk-entrypoint"]

LABEL org.opencontainers.image.title="RustDesk Server (Debian 13)" \
      org.opencontainers.image.description="Hardened, rootless source-built multi-arch RustDesk Server (hbbs + hbbr) on Debian 13 (trixie-slim), maintained by Daniel G. Cosenza from FNX Labs." \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/rustdesk" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.version="${RUSTDESK_VERSION}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs" \
      io.github.dgcosenza.rustdesk.upstream_version="${RUSTDESK_VERSION}" \
      io.github.dgcosenza.rustdesk.rust_version="${RUST_VERSION}"
