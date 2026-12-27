#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$ROOT/work"
git clone --depth=1 https://github.com/cheipstudio-cmyk/cheip-os.git "$ROOT/work/cheip-os"
echo "Cheip OS checked out at:"
git -C "$ROOT/work/cheip-os" log -1 --oneline
echo
echo "Read work/cheip-os/docs/PORTING.md and docs/ARCHITECTURE.md before device integration."
