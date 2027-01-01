# RustDesk Server - Hardened Debian 13 (trixie-slim) Rendezvous & Relay

[![Daily CI](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/daily.yml/badge.svg)](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/daily.yml)
[![OpenSSF Scorecard Workflow](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/scorecard.yml/badge.svg)](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/scorecard.yml)
[![Gitleaks Secret Scan](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/gitleaks.yml)
[![Public Content Check](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/public-check.yml/badge.svg)](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/public-check.yml)
[![Static Security](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/static-security.yml/badge.svg)](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/static-security.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/dgcosenza/rustdesk-docker/badge)](https://scorecard.dev/viewer/?uri=github.com/dgcosenza/rustdesk-docker)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/17213/badge)](https://www.bestpractices.dev/projects/17213)

[![Trivy + Grype CVEs](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Frustdesk%2Fcves.json&logo=trivy&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/security/code-scanning)
[![Supply Chain: Cosign + SLSA L3 + SBOM](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Frustdesk%2Fsupply-chain.json)](https://github.com/dgcosenza/rustdesk-docker/attestations)
[![Rootless Runtime](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Frustdesk%2Frootless.json&logo=linux&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/blob/main/Dockerfile)
[![SBOM: SPDX + CycloneDX](https://img.shields.io/badge/SBOM-SPDX%20%2B%20CycloneDX-0A7BBB?logo=spdx&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/releases/latest)
[![Base OS](https://img.shields.io/badge/base-Debian%2013%20(trixie--slim)-A81D33?logo=debian&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/blob/main/Dockerfile)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker#supported-architectures)
[![Healthcheck: CI Verified](https://img.shields.io/badge/healthcheck-CI%20verified-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker#healthcheck)
[![Renovate Enabled](https://img.shields.io/badge/renovate-enabled-1A1F6C?logo=renovate&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/blob/main/renovate.json)
[![Dependabot Enabled](https://img.shields.io/badge/dependabot-enabled-025E8C?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/blob/main/.github/dependabot.yml)
[![Daily Rebuilds](https://img.shields.io/badge/rebuilds-daily-2088FF?logo=githubactions&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/actions/workflows/daily.yml)

[![Latest Release](https://img.shields.io/github/v/release/dgcosenza/rustdesk-docker?label=version&logo=github)](https://github.com/dgcosenza/rustdesk-docker/releases/latest)
[![Release Date](https://img.shields.io/github/release-date/dgcosenza/rustdesk-docker?label=released&logo=github)](https://github.com/dgcosenza/rustdesk-docker/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/dgcosenza/rustdesk-docker?logo=github)](https://github.com/dgcosenza/rustdesk-docker/commits/main)
[![Docker Pulls](https://img.shields.io/docker/pulls/dgcosenza/rustdesk?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/rustdesk)
[![Docker Image Size](https://img.shields.io/docker/image-size/dgcosenza/rustdesk/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/rustdesk)
[![Registries: Docker Hub + GHCR + GitLab](https://img.shields.io/badge/registries-Docker%20Hub%20%2B%20GHCR%20%2B%20GitLab-2496ED?logo=docker&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/pkgs/container/rustdesk)
[![Packaging License: MIT](https://img.shields.io/badge/packaging-MIT-blue?logo=opensourceinitiative&logoColor=white)](https://github.com/dgcosenza/rustdesk-docker/blob/main/LICENSE)
[![Upstream License](https://img.shields.io/badge/upstream-AGPL--3.0--only-green?logo=opensourceinitiative&logoColor=white)](https://github.com/rustdesk/rustdesk-server/blob/master/LICENCE)
[![GitHub Issues](https://img.shields.io/github/issues/dgcosenza/rustdesk-docker?logo=github)](https://github.com/dgcosenza/rustdesk-docker/issues)
[![FNX Labs Catalog](https://img.shields.io/badge/catalog-FNX%20Labs-0b1020?logo=githubpages&logoColor=white)](https://dgcosenza.github.io/)
[![Retention Policy](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcatalog%2Fretention.json)](https://dgcosenza.github.io/#retention-policy)

> **What it is for (Web Desktops, Remote & VMs):** Self-hosted RustDesk remote desktop rendezvous and relay server (hbbs + hbbr) for private, end-to-end encrypted remote support as a TeamViewer/AnyDesk alternative.

A hardened, rootless, read-only-rootfs-compatible **RustDesk Server** (`hbbs`, `hbbr`, and `rustdesk-utils`) compiled from official `rustdesk/rustdesk-server` source on **Debian 13 (`trixie-slim`)** - maintained by **Daniel G. Cosenza from FNX Labs**.

- **Docker Hub:** [`dgcosenza/rustdesk`](https://hub.docker.com/r/dgcosenza/rustdesk)
- **GitHub Container Registry (GHCR):** [`ghcr.io/dgcosenza/rustdesk`](https://github.com/dgcosenza/rustdesk-docker/pkgs/container/rustdesk) (identical signed multi-arch digest)
- **GitLab Container Registry:** [`registry.gitlab.com/dgcosenza/containers/rustdesk`](https://gitlab.com/dgcosenza/containers/container_registry/13089936) (identical signed digest)
- **Source Repository:** [`dgcosenza/rustdesk-docker`](https://github.com/dgcosenza/rustdesk-docker)

## Overview

`dgcosenza/rustdesk` replaces both `rustdesk/rustdesk-server-s6` (combined `MODE=both`, default) and `rustdesk/rustdesk-server` (standalone `command: ["hbbs", ...]` or `command: ["hbbr"]`) in a single rootless (`UID/GID 1000:1000`) multi-arch container with zero s6-overlay overhead, `tini` PID 1, `ENCRYPTED_ONLY=1` support, Docker secret keypair validation via `rustdesk-utils`, and mode-aware TCP port healthchecks.

## Current Versions

<!-- versions:start -->
| Component | Resolved Version |
| --- | --- |
| RustDesk Server | `1.1.16` |
| Rust toolchain | `1.101.0` |
| Base OS | `Debian 13.8 (trixie-slim)` |
| Architectures | `linux/amd64, linux/arm64` |
| Uncompressed size (per arch) | `amd64: 37.8 MB, arm64: 114.7 MB` |
| Last verified build (UTC) | `2027-01-01` |
| Published multi-arch digest | `dgcosenza/rustdesk@sha256:bdd86343ec9676129df507d425fdf588c036b0178d69a72f71d841d4f9e61f8a` |
| GHCR mirror | `ghcr.io/dgcosenza/rustdesk@sha256:bdd86343ec9676129df507d425fdf588c036b0178d69a72f71d841d4f9e61f8a` |
| GitLab mirror | `registry.gitlab.com/dgcosenza/containers/rustdesk@sha256:bdd86343ec9676129df507d425fdf588c036b0178d69a72f71d841d4f9e61f8a` |
| Supply chain | Cosign OIDC signed + SPDX & CycloneDX SBOM attestations + SLSA Build L3 provenance |
| Security gate (Trivy + Grype on SBOM) | **0 fixable findings of any severity** (17 upstream-unfixed) |
<!-- versions:end -->

## Supported Tags

Identical signed multi-arch digests are published to **Docker Hub** (`dgcosenza/rustdesk`), **GHCR** (`ghcr.io/dgcosenza/rustdesk`), and **GitLab Container Registry** (`registry.gitlab.com/dgcosenza/containers/rustdesk`).

| Tag | Policy | Description |
| --- | --- | --- |
| `latest` | Moving | Latest verified multi-arch build passing all CVE, Dive, and smoke gates. |
| `<version>` (e.g. `1.1.16`) | Moving | Latest verified build for that upstream `rustdesk-server` release. |
| `<version>-<YYYYMMDD>` | **Immutable** | Date-stamped daily security rebuild. |
| `sha-<short>` | **Immutable** | Git commit tag from this repository. |

**Retention policy:** Floating/series tags (`latest`, version series) and GitHub Releases are kept indefinitely; current + 2 prior upstream versions are protected; daily `*-YYYYMMDD` snapshots are retained for **30 days** (min 14) and `sha-*` tags for **14 days** (min 7), pruned weekly on Sundays - see the [FNX Labs Retention & Cleanup Policy](https://dgcosenza.github.io/#retention-policy).
## Supported Architectures

| Architecture | Status | Verification |
| --- | --- | --- |
| `linux/amd64` | **Published & natively tested** | Native Rust build, combined + standalone `hbbs`/`hbbr` smoke test, Dive >= 95%, Trivy + Grype 0 fixable CVEs, Cosign OIDC, SLSA L3. |
| `linux/arm64` | **Published & natively tested** | Native Rust build, combined + standalone `hbbs`/`hbbr` smoke test, Dive >= 95%, Trivy + Grype 0 fixable CVEs, Cosign OIDC, SLSA L3. |

## Quick Start

> **Volume ownership note:** `docker-compose.example.yml` defaults to a named Docker volume so non-root runtime permissions (`1000:1000`) are initialized automatically; if switching to a host bind mount, pre-create the directory owned by `1000:1000` (`mkdir -p ./data && chown 1000:1000 ./data`) before `docker compose up -d`.

```bash
mkdir -p ./data && chown 1000:1000 ./data
docker run -d --name rustdesk --restart unless-stopped \
  --read-only --tmpfs /tmp:uid=1000,gid=1000 \
  --cap-drop ALL --security-opt no-new-privileges:true \
  -p 21115:21115/tcp -p 21116:21116/tcp -p 21116:21116/udp -p 21117:21117/tcp \
  -v "$(pwd)/data:/data" \
  -e RELAY="rustdesk.example.test:21117" -e ENCRYPTED_ONLY="1" \
  dgcosenza/rustdesk:latest
```

## Compose Example

See [`docker-compose.example.yml`](https://github.com/dgcosenza/rustdesk-docker/blob/main/docker-compose.example.yml).

## Configuration

| Variable | Default | Description |
| --- | --- | --- |
| `MODE` | `both` | Service mode: `both` (runs `hbbr` + `hbbs`), `hbbs` (rendezvous only), or `hbbr` (relay only). Overridden when passing `hbbs`/`hbbr` directly as container command. |
| `RELAY` | *(empty)* | External relay address passed to `hbbs -r` (e.g. `rustdesk.example.test:21117`). |
| `ENCRYPTED_ONLY` | `0` | Set to `1` to enforce key-authenticated connections (`-k _`). |
| `KEY_PUB` / `KEY_PRIV` | *(empty)* | Optional Ed25519 keypair (prefer `/run/secrets/key_pub` and `/run/secrets/key_priv`). Auto-generated in `/data` when omitted. |
| `TZ` | `Etc/UTC` | Container timezone. |

**Ports:** `21115/tcp` (NAT type test), `21116/tcp` + `21116/udp` (ID registration & heartbeat), `21117/tcp` (relay), `21118/tcp` & `21119/tcp` (optional web clients). **Volumes:** `/data` (SQLite DB + Ed25519 keys, owned by `1000:1000`). **User:** `rustdesk` (`UID/GID 1000:1000`). **PID 1:** `tini`.

## Healthcheck

```dockerfile
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD ["/usr/local/bin/rustdesk-healthcheck"]
```

Performs mode-aware live TCP probes on `127.0.0.1:21116` (`hbbs`) and/or `127.0.0.1:21117` (`hbbr`). Verified on both `amd64` and `arm64`; do not disable in Compose.

## Upgrade / Migration from `rustdesk/rustdesk-server` or `rustdesk-server-s6`

1. Ensure `/data` (containing `id_ed25519`, `id_ed25519.pub`, and `db_v2.sqlite3`) is owned by `1000:1000`.
2. Switch the image to `dgcosenza/rustdesk@sha256:<digest>`; both single-container `RELAY`/`ENCRYPTED_ONLY` and split `command: ["hbbs"]`/`command: ["hbbr"]` deployments work unmodified.

## Supply-Chain Verification

```bash
cosign verify \
  --certificate-identity-regexp="^https://github\.com/dgcosenza/rustdesk-docker/\.github/workflows/daily\.yml@refs/heads/main$" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/dgcosenza/rustdesk:latest

# Identical signed digests are also verifiable on Docker Hub (dgcosenza/rustdesk:latest) and GitLab (registry.gitlab.com/dgcosenza/containers/rustdesk:latest)

gh attestation verify oci://ghcr.io/dgcosenza/rustdesk:latest --owner dgcosenza
```

## Security

- **0 fixable vulnerabilities of any severity:** Hard-gated by **Trivy** (`UNKNOWN`–`CRITICAL`, `--ignore-unfixed`, exit 1) and **Grype** on Syft SPDX SBOM (`--only-fixed --fail-on negligible`) on both `amd64` and `arm64`.
- **Rootless & immutable:** Runs as UID/GID `1000:1000` with `cap_drop: [ALL]`, `no-new-privileges:true`, and `read_only: true`.
- **No compilers in runtime:** Rust toolchain and build dependencies remain strictly in Stage 1.
- Report issues via [`SECURITY.md`](https://github.com/dgcosenza/rustdesk-docker/blob/main/SECURITY.md).

## Build Locally

```bash
docker buildx build --platform linux/amd64 --load -t dgcosenza/rustdesk:local .
./tests/smoke.sh dgcosenza/rustdesk:local
```

## Update Policy

[`.github/workflows/daily.yml`](https://github.com/dgcosenza/rustdesk-docker/blob/main/.github/workflows/daily.yml) runs daily at **05:39 UTC** with `--no-cache`: resolves latest `rustdesk/rustdesk-server` release, Rust toolchain, and `debian:13.8-slim` digest; compiles and tests `hbbs` + `hbbr` + `rustdesk-utils` with Dive + Trivy + Grype gates on `amd64` and `arm64`; publishes identical Cosign-signed SLSA L3 digests to Docker Hub, GHCR, and GitLab Container Registry; syncs docs & Hub overview; and manages a single `ci-failure` issue.

## Design Decisions

- **Source-built native binaries on `debian:13.8-slim`:** Transparent provenance from tagged `rustdesk/rustdesk-server` commits rather than opaque prebuilt binaries.
- **`tini` dual-process supervisor instead of s6-overlay:** Runs `hbbr` + `hbbs` cleanly as non-root UID `1000` with read-only rootfs and exits immediately if either daemon terminates.

## License

- **Packaging, scripts, workflows, and documentation (`packaging: MIT`):** [MIT License](https://github.com/dgcosenza/rustdesk-docker/blob/main/LICENSE) - copyright **Daniel G. Cosenza from FNX Labs**.
- **Upstream `rustdesk/rustdesk-server` (`upstream: AGPL-3.0-only`):** [AGPL-3.0](https://github.com/rustdesk/rustdesk-server/blob/master/LICENCE). See [`THIRD-PARTY-NOTICES.md`](https://github.com/dgcosenza/rustdesk-docker/blob/main/THIRD-PARTY-NOTICES.md).

## Credits

Maintained by **Daniel G. Cosenza from FNX Labs**. Upstream: [rustdesk/rustdesk-server](https://github.com/rustdesk/rustdesk-server).
