#!/usr/bin/env bash
set -euo pipefail

cd /data

# Optional Docker secrets or env-injected Ed25519 keypair (compatible with rustdesk-server-s6)
if [ ! -f /data/id_ed25519.pub ] && [ -r /run/secrets/key_pub ]; then
  cp /run/secrets/key_pub /data/id_ed25519.pub
  echo "Public key provisioned from /run/secrets/key_pub."
fi
if [ ! -f /data/id_ed25519 ] && [ -r /run/secrets/key_priv ]; then
  cp /run/secrets/key_priv /data/id_ed25519
  echo "Private key provisioned from /run/secrets/key_priv."
fi
if [ ! -f /data/id_ed25519.pub ] && [ -n "${KEY_PUB:-}" ]; then
  printf '%s' "${KEY_PUB}" > /data/id_ed25519.pub
  echo "Public key provisioned from KEY_PUB."
fi
if [ ! -f /data/id_ed25519 ] && [ -n "${KEY_PRIV:-}" ]; then
  printf '%s' "${KEY_PRIV}" > /data/id_ed25519
  echo "Private key provisioned from KEY_PRIV."
fi

if [ -f /data/id_ed25519.pub ] && [ ! -f /data/id_ed25519 ]; then
  echo "ERROR: /data/id_ed25519.pub exists without /data/id_ed25519." >&2
  exit 1
fi
if [ ! -f /data/id_ed25519.pub ] && [ -f /data/id_ed25519 ]; then
  echo "ERROR: /data/id_ed25519 exists without /data/id_ed25519.pub." >&2
  exit 1
fi
if [ -f /data/id_ed25519.pub ] && [ -f /data/id_ed25519 ]; then
  chmod 0600 /data/id_ed25519.pub /data/id_ed25519
  /usr/bin/rustdesk-utils validatekeypair "$(cat /data/id_ed25519.pub)" "$(cat /data/id_ed25519)"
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
