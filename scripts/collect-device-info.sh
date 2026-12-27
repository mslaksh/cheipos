#!/usr/bin/env bash
set -Eeuo pipefail
OUT="${1:-artifacts/device-info}"
mkdir -p "$OUT"
command -v adb >/dev/null || { echo "adb not installed; install Android platform-tools first."; exit 2; }
command -v fastboot >/dev/null || echo "fastboot not installed; skipping fastboot variables."
adb devices -l | tee "$OUT/adb-devices.txt"
adb shell getprop > "$OUT/getprop.txt" 2>&1 || true
adb shell uname -a > "$OUT/uname.txt" 2>&1 || true
adb shell cat /proc/cmdline > "$OUT/cmdline.txt" 2>&1 || true
adb shell cat /proc/partitions > "$OUT/partitions.txt" 2>&1 || true
adb shell ls -l /dev/block/by-name > "$OUT/by-name.txt" 2>&1 || true
adb shell ls -l /sys/firmware/devicetree/base > "$OUT/devicetree-root.txt" 2>&1 || true
adb shell dmesg > "$OUT/dmesg.txt" 2>&1 || true
if command -v fastboot >/dev/null; then
  fastboot getvar all > "$OUT/fastboot-vars.txt" 2>&1 || true
fi
echo "Saved device diagnostics under $OUT"
echo "Review and redact serial numbers, IMEI, MAC addresses and other identifiers before sharing."
