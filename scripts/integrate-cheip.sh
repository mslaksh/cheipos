#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT/config/build.env"
[[ -f "$ENV_FILE" ]] || { echo "Missing config/build.env" >&2; exit 2; }
# shellcheck disable=SC1090
source "$ENV_FILE"
if [[ "${PMOS_DEVICE_PORT_READY:-false}" != "true" || -z "${PMOS_DEVICE:-}" ]]; then
  cat >&2 <<'EOF'
BLOCKED: Cheip integration is not ready.

First create and boot a real postmarketOS device port for LXX503. Cheip OS's
documented porting flow requires postmarketOS on the phone before adding the
Cheip packages. A vendor Android kernel build is not sufficient.

Set PMOS_DEVICE_PORT_READY=true and PMOS_DEVICE to the real pmaports device
package only after you have verified a working postmarketOS boot.
EOF
  exit 20
fi
"$ROOT/scripts/fetch-sources.sh"
CHEIP="$ROOT/work/cheip-os"
[[ -d "$CHEIP" ]] || { echo "Cheip OS checkout missing"; exit 2; }
cd "$CHEIP"
if [[ ! -x ./scripts/pmaports-cheip.sh ]]; then
  echo "Upstream integration script not found; inspect current upstream PORTING.md." >&2
  exit 3
fi
echo "Cheip source is ready. The pmaports integration and pmbootstrap image build must be run in a controlled, device-specific environment."
echo "Do not flash the resulting image until partition mapping and boot method are verified."
