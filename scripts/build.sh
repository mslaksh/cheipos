#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-diagnostics}"
mkdir -p "$ROOT/artifacts"
case "$MODE" in
  diagnostics)
    echo "LXX503 Cheip OS bring-up diagnostics"
    echo "Host: $(uname -a)"
    for c in git python3 make gcc aarch64-linux-gnu-gcc dtc; do
      if command -v "$c" >/dev/null 2>&1; then printf '%-28s %s\n' "$c" "$(command -v "$c")"
      else printf '%-28s MISSING\n' "$c"; fi
    done
    python3 -m json.tool "$ROOT/device/lxx503/device.json" >/dev/null
    cp "$ROOT/device/lxx503/device.json" "$ROOT/artifacts/device.json"
    echo "Diagnostics complete. No phone image was produced."
    ;;
  kernel)
    "$ROOT/scripts/build-mainline-kernel.sh"
    ;;
  cheip)
    "$ROOT/scripts/integrate-cheip.sh"
    ;;
  *)
    echo "Usage: $0 {diagnostics|kernel|cheip}" >&2
    exit 2
    ;;
esac
