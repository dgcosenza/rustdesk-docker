# Changelog

All notable changes to this image are documented in this file.
Maintainer: **Daniel G. Cosenza from FNX Labs**.

<!-- changelog:auto -->

## [1.1.16] — 2026-11-28

### Automated Daily Build
- Verified components: RustDesk Server `1.1.16`, Rust toolchain `1.100.0`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: no new upstream release since previous build; refreshed base OS and dependencies.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (13 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR): `dgcosenza/rustdesk@sha256:bd66beaeeaa6c309cfd4dd3c4793b3d673bf783fadf44c218ccf8994d87bf195` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

---

## [1.1.16] — 2026-11-27

### Added
- Initial hardened multi-arch (`linux/amd64`, `linux/arm64`) Debian 13 (`trixie-slim`) RustDesk Server `1.1.16` (`hbbs`, `hbbr`, `rustdesk-utils`) compiled from official source with rootless execution, read-only rootfs compatibility, mode-aware TCP healthcheck, Cosign OIDC signing, SPDX/CycloneDX SBOMs, and SLSA Build L3 provenance.
