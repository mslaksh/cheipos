#!/usr/bin/env bash
set -Eeuo pipefail
if [[ -f /etc/debian_version ]]; then
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends \
    git ca-certificates curl wget xz-utils unzip zip rsync file bc bison flex \
    build-essential gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu \
    libssl-dev libelf-dev libncurses-dev dwarves python3 python3-pip \
    device-tree-compiler cpio kmod
else
  echo "This helper currently supports Debian/Ubuntu GitHub runners." >&2
  exit 2
fi
python3 --version
git --version
aarch64-linux-gnu-gcc --version
