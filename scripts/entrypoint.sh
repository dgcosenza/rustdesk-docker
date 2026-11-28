#!/usr/bin/env bash
set -euo pipefail

DATA_DIR="/data"
if [ ! -w "${DATA_DIR}" ]; then
  if awk -v d="${DATA_DIR}" '$2 == d {f=1} END {exit !f}' /proc/mounts 2>/dev/null && [ "${ALLOW_EPHEMERAL_FALLBACK:-false}" != "true" ]; then
    echo "ERROR: Mounted volume ${DATA_DIR} is not writable by UID $(id -u):GID $(id -g)." >&2
    echo "Fix: run 'chown -R $(id -u):$(id -g) <host_data_dir>' or use a Docker named volume (or set ALLOW_EPHEMERAL_FALLBACK=true)." >&2
    exit 1
  fi
  echo "WARN: ${DATA_DIR} is not writable by uid $(id -u):$(id -g); using ephemeral /tmp/rustdesk-data." >&2
  DATA_DIR="/tmp/rustdesk-data"
  mkdir -p "${DATA_DIR}"
fi
mkdir -p "${DATA_DIR}/.config/rustdesk"
export HOME="${DATA_DIR}"
export XDG_CONFIG_HOME="${DATA_DIR}/.config"
cd "${DATA_DIR}"

# Optional Docker secrets or env-injected Ed25519 keypair (compatible with rustdesk-server-s6)
if [ ! -f "${DATA_DIR}/id_ed25519.pub" ] && [ -r /run/secrets/key_pub ]; then
  cp /run/secrets/key_pub "${DATA_DIR}/id_ed25519.pub"
  echo "Public key provisioned from /run/secrets/key_pub."
fi
if [ ! -f "${DATA_DIR}/id_ed25519" ] && [ -r /run/secrets/key_priv ]; then
  cp /run/secrets/key_priv "${DATA_DIR}/id_ed25519"
  echo "Private key provisioned from /run/secrets/key_priv."
fi
if [ ! -f "${DATA_DIR}/id_ed25519.pub" ] && [ -n "${KEY_PUB:-}" ]; then
  printf '%s' "${KEY_PUB}" > "${DATA_DIR}/id_ed25519.pub"
  echo "Public key provisioned from KEY_PUB."
fi
if [ ! -f "${DATA_DIR}/id_ed25519" ] && [ -n "${KEY_PRIV:-}" ]; then
  printf '%s' "${KEY_PRIV}" > "${DATA_DIR}/id_ed25519"
  echo "Private key provisioned from KEY_PRIV."
fi

if [ -f "${DATA_DIR}/id_ed25519.pub" ] && [ ! -f "${DATA_DIR}/id_ed25519" ]; then
  echo "ERROR: ${DATA_DIR}/id_ed25519.pub exists without ${DATA_DIR}/id_ed25519." >&2
  exit 1
fi
if [ ! -f "${DATA_DIR}/id_ed25519.pub" ] && [ -f "${DATA_DIR}/id_ed25519" ]; then
  echo "ERROR: ${DATA_DIR}/id_ed25519 exists without ${DATA_DIR}/id_ed25519.pub." >&2
  exit 1
fi
if [ -f "${DATA_DIR}/id_ed25519.pub" ] && [ -f "${DATA_DIR}/id_ed25519" ]; then
  chmod 0600 "${DATA_DIR}/id_ed25519.pub" "${DATA_DIR}/id_ed25519"
  /usr/bin/rustdesk-utils validatekeypair "$(cat "${DATA_DIR}/id_ed25519.pub")" "$(cat "${DATA_DIR}/id_ed25519")"
fi

# Direct binary invocation drop-in (e.g. command: ["hbbs", "-r", "..."] or ["hbbr"])
if [ "$#" -gt 0 ]; then
  case "$1" in
    hbbs|/usr/bin/hbbs)
      printf 'hbbs\n' > /tmp/rustdesk.mode
      exec "$@"
      ;;
    hbbr|/usr/bin/hbbr)
      printf 'hbbr\n' > /tmp/rustdesk.mode
      exec "$@"
      ;;
    *)
      exec "$@"
      ;;
  esac
fi

HBBS_ARGS=()
HBBR_ARGS=()
if [ -n "${RELAY:-}" ]; then
  HBBS_ARGS+=(-r "${RELAY}")
fi
if [ "${ENCRYPTED_ONLY:-0}" = "1" ]; then
  HBBS_ARGS+=(-k _)
  HBBR_ARGS+=(-k _)
fi

MODE="${MODE:-both}"
printf '%s\n' "${MODE}" > /tmp/rustdesk.mode

case "${MODE}" in
  hbbs)
    exec /usr/bin/hbbs "${HBBS_ARGS[@]}"
    ;;
  hbbr)
    exec /usr/bin/hbbr "${HBBR_ARGS[@]}"
    ;;
  both)
    /usr/bin/hbbr "${HBBR_ARGS[@]}" &
    HBBR_PID=$!
    sleep 1
    /usr/bin/hbbs "${HBBS_ARGS[@]}" &
    HBBS_PID=$!
    cleanup() {
      kill -TERM "${HBBS_PID}" "${HBBR_PID}" 2>/dev/null || true
      wait "${HBBS_PID}" "${HBBR_PID}" 2>/dev/null || true
      exit 0
    }
    trap cleanup TERM INT
    wait -n "${HBBS_PID}" "${HBBR_PID}"
    rc=$?
    kill -TERM "${HBBS_PID}" "${HBBR_PID}" 2>/dev/null || true
    wait "${HBBS_PID}" "${HBBR_PID}" 2>/dev/null || true
    exit "${rc}"
    ;;
  *)
    echo "ERROR: unsupported MODE='${MODE}' (expected both, hbbs, or hbbr)." >&2
    exit 1
    ;;
esac
