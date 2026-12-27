# LXX503 device bring-up notes

Do not copy vendor firmware blobs into this repository. Keep private stock dumps outside Git.

Required evidence before GUI integration:
1. Mainline kernel boots on the device.
2. `dmesg` captured over serial/USB networking.
3. DRM card and render node appear (`/dev/dri/card0`, `/dev/dri/renderD128` as applicable).
4. Mesa can initialize the GPU.
5. Touch input is functional.
6. postmarketOS starts reliably after cold boot and reboot.

Record exact panel, touch controller, PMIC, Wi-Fi/BT, audio codec, camera sensors, modem and storage identifiers from the stock device tree, kernel logs and firmware. Do not guess GPIOs, regulator voltages or MMIO addresses.
