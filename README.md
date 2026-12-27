# Cheip OS port scaffold — Lava Blaze 5G (LXX503)

**Status: experimental bring-up scaffold, NOT a bootable ROM.**

Cheip OS requires a **mainline Linux kernel with DRM/KMS and a Mesa GPU driver**. The Lava Blaze 5G is an MT6833 device commonly reported with Android vendor kernel 4.19.191. A vendor-kernel build or a successful Android boot-image build is not enough to run Cheip OS.

This repository intentionally does not create or flash a fake `boot.img`. It provides:
- GitHub Actions environment checks and reproducible build logs.
- A device-port manifest and kernel-build entry point.
- A guarded postmarketOS/Cheip integration entry point that refuses to run until a real LXX503 postmarketOS device port exists.
- No automatic flashing.

## Hardware facts to verify on your exact handset

- Model/codename: `LXX503`
- SoC: MediaTek `MT6833` (Dimensity 810)
- Architecture: ARM64
- Android kernel reported for this model: `4.19.191`
- Android partitioning reported: A/B and dynamic partitions. Confirm with `fastboot getvar all` and `adb shell` on your unit.

## Repository layout

```text
.
├── .github/workflows/port-build.yml
├── device/lxx503/device.json
├── device/lxx503/README.md
├── config/build.env.example
├── scripts/
│   ├── setup-host.sh
│   ├── collect-device-info.sh
│   ├── fetch-sources.sh
│   ├── build-mainline-kernel.sh
│   ├── integrate-cheip.sh
│   └── build.sh
└── .gitignore
```

## First steps

1. Create a GitHub repository and upload this scaffold.
2. Run **Actions → LXX503 port build → Run workflow**. Initially select `diagnostics`.
3. Connect the phone to a computer with ADB/fastboot and collect its information using `scripts/collect-device-info.sh`.
4. Obtain or develop a **mainline** Linux kernel/device tree for MT6833/LXX503. A vendor 4.19 tree is not a substitute.
5. Only after the kernel boots postmarketOS, has display/touch/USB networking, and exposes working DRM/Mesa, proceed to Cheip integration.

## Configure a kernel source

Copy `config/build.env.example` to `config/build.env` and set:
- `KERNEL_REPO`: URL of a verified mainline-capable LXX503 kernel tree.
- `KERNEL_REF`: branch/tag/commit.
- `KERNEL_DEFCONFIG`: actual defconfig for that tree.
- `KERNEL_IMAGE`: actual output image name (`Image`/`Image.gz` etc.).

Do not point this at an ordinary Android vendor kernel and expect Cheip OS to work.

## Build modes

- `diagnostics`: checks host tools and records device manifest; safe default.
- `kernel`: clones the configured kernel source and attempts a kernel build. Requires a verified source and correct defconfig.
- `cheip`: deliberately gated. Requires a real postmarketOS device port and booted postmarketOS base image. It does not flash anything.

## Important safety

Do not run `fastboot flash`, `fastboot erase`, `fastboot format`, or bootloader patching from CI. Keep a full stock firmware/partition backup and a tested stock recovery path before any device-side experiment. A public report exists of a Kaeru/LXX503 bootloader patch build that bootlooped; treat experimental boot-chain modifications as high risk.

## Upstream references

- Cheip OS: https://github.com/cheipstudio-cmyk/cheip-os
- Cheip OS porting guide: https://github.com/cheipstudio-cmyk/cheip-os/blob/main/docs/PORTING.md
- Cheip OS architecture: https://github.com/cheipstudio-cmyk/cheip-os/blob/main/docs/ARCHITECTURE.md
- postmarketOS: https://postmarketos.org/
- Your known LXX503 Android kernel repository (inspect before use): https://github.com/mslaksh/android_kernel_lava_LXX503

## Current realistic milestone

**Milestone 1:** mainline kernel + postmarketOS console boots and USB SSH works.

**Milestone 2:** display, touch, charging, Wi-Fi, GPU/DRM/Mesa work.

**Milestone 3:** Cheip OS package integration and graphical shell boot.

A full GUI image is not technically claimable until milestones 1 and 2 are demonstrated on the actual phone.
