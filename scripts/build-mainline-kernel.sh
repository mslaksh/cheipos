#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT/config/build.env"
[[ -f "$ENV_FILE" ]] || { echo "Missing config/build.env; copy config/build.env.example and edit it." >&2; exit 2; }
# shellcheck disable=SC1090
source "$ENV_FILE"
: "${KERNEL_REPO:?Set KERNEL_REPO to a verified LXX503 mainline-capable kernel repository}"
: "${KERNEL_REF:?Set KERNEL_REF}"
: "${KERNEL_DEFCONFIG:?Set the real defconfig name}"
: "${KERNEL_IMAGE:=Image}"
: "${ARCH:=arm64}"
: "${CROSS_COMPILE:=aarch64-linux-gnu-}"
: "${JOBS:=2}"
case "$KERNEL_REPO" in
  https://*|git@*) ;;
  *) echo "KERNEL_REPO must be an HTTPS or SSH Git URL." >&2; exit 2 ;;
esac
mkdir -p "$ROOT/work" "$ROOT/artifacts/kernel"
if [[ ! -d "$ROOT/work/kernel/.git" ]]; then
  git clone "$KERNEL_REPO" "$ROOT/work/kernel"
fi
git -C "$ROOT/work/kernel" fetch --depth=1 origin "$KERNEL_REF"
git -C "$ROOT/work/kernel" checkout --detach FETCH_HEAD
KDIR="$ROOT/work/kernel"
echo "Kernel commit: $(git -C "$KDIR" rev-parse HEAD)"
make -C "$KDIR" ARCH="$ARCH" CROSS_COMPILE="$CROSS_COMPILE" "$KERNEL_DEFCONFIG"
make -C "$KDIR" ARCH="$ARCH" CROSS_COMPILE="$CROSS_COMPILE" olddefconfig
make -C "$KDIR" ARCH="$ARCH" CROSS_COMPILE="$CROSS_COMPILE" -j"$JOBS" "$KERNEL_IMAGE" dtbs
find "$KDIR/arch/arm64/boot" -maxdepth 3 -type f \
  \( -name 'Image' -o -name 'Image.gz' -o -name '*.dtb' -o -name '*.dtbo' \) \
  -exec cp --parents '{}' "$ROOT/artifacts/kernel/" \;
cp "$KDIR/.config" "$ROOT/artifacts/kernel/kernel.config"
git -C "$KDIR" rev-parse HEAD > "$ROOT/artifacts/kernel/source-commit.txt"
echo "Kernel artifacts copied. This does NOT prove the kernel is bootable on LXX503."
