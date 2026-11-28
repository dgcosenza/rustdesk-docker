#!/usr/bin/env bash
set -euo pipefail
IMAGE="${1:?Usage: $0 <image-ref>}"
CTR_BOTH="rustdesk-both-$$"
CTR_HBBS="rustdesk-hbbs-$$"
CTR_HBBR="rustdesk-hbbr-$$"
TMP_BOTH="$(mktemp -d)"
TMP_SINGLE="$(mktemp -d)"

cleanup() {
  docker rm -f "$CTR_BOTH" "$CTR_HBBS" "$CTR_HBBR" >/dev/null 2>&1 || true
  rm -rf "$TMP_BOTH" "$TMP_SINGLE"
}
trap cleanup EXIT

chmod 777 "$TMP_BOTH" "$TMP_SINGLE"

echo "==> Starting combined RustDesk Server (MODE=both, non-root UID 1000)"
docker run -d --name "$CTR_BOTH" \
  --read-only --tmpfs /tmp:uid=1000,gid=1000 \
  --cap-drop ALL --security-opt no-new-privileges:true \
  -v "${TMP_BOTH}:/data" \
  -e RELAY="127.0.0.1:21117" \
  -e ENCRYPTED_ONLY="1" \
  "$IMAGE" >/dev/null

echo "==> Waiting for Docker HEALTHCHECK status=healthy (MODE=both)"
for _ in $(seq 1 35); do
  st="$(docker inspect -f '{{.State.Health.Status}}' "$CTR_BOTH")"
  [ "$st" = "healthy" ] && break
  sleep 1
done
if [ "$(docker inspect -f '{{.State.Health.Status}}' "$CTR_BOTH")" != "healthy" ]; then
  docker logs "$CTR_BOTH" || true
  exit 1
fi

echo "==> Verifying non-root execution, Ed25519 keypair generation, and rustdesk-utils"
[ "$(docker exec "$CTR_BOTH" id -u)" = "1000" ]
test -s "${TMP_BOTH}/id_ed25519.pub"
test -s "${TMP_BOTH}/id_ed25519"
docker exec "$CTR_BOTH" sh -c 'rustdesk-utils validatekeypair "$(cat /data/id_ed25519.pub)" "$(cat /data/id_ed25519)"'

echo "==> Verifying standalone hbbs and hbbr drop-in commands"
docker run -d --name "$CTR_HBBR" -v "${TMP_SINGLE}:/data" "$IMAGE" hbbr >/dev/null
docker run -d --name "$CTR_HBBS" -v "${TMP_SINGLE}:/data" "$IMAGE" hbbs -r 127.0.0.1 >/dev/null
for c in "$CTR_HBBR" "$CTR_HBBS"; do
  for _ in $(seq 1 25); do
    st="$(docker inspect -f '{{.State.Health.Status}}' "$c")"
    [ "$st" = "healthy" ] && break
    sleep 1
  done
  if [ "$(docker inspect -f '{{.State.Health.Status}}' "$c")" != "healthy" ]; then
    docker logs "$c" || true
    exit 1
  fi
done

echo "==> Negative healthcheck test (stopped services)"
if docker run --rm --entrypoint /usr/local/bin/rustdesk-healthcheck "$IMAGE"; then
  echo "ERROR: healthcheck passed with no RustDesk listener!" >&2
  exit 1
fi
echo "==> RustDesk Server smoke test PASSED."
