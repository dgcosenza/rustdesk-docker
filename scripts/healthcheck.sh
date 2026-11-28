#!/usr/bin/env bash
set -euo pipefail

check_port() {
  local port="$1"
  timeout 3 bash -c "exec 3<>/dev/tcp/127.0.0.1/${port}" 2>/dev/null
}

MODE="both"
[ -r /tmp/rustdesk.mode ] && MODE="$(tr -d '\r\n' < /tmp/rustdesk.mode)"

case "${MODE}" in
  hbbs)
    check_port 21116
    ;;
  hbbr)
    check_port 21117
    ;;
  both)
    check_port 21116 && check_port 21117
    ;;
  *)
    exit 1
    ;;
esac
