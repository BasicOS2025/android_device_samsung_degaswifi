# Samsung Galaxy Tab 4 7.0 Wi-Fi (SM-T230 / degaswifi)

Unofficial LineageOS 24 device configuration and TWRP 12.1 configuration.

## Contents and kernel status

- The repository root contains the Android device configuration.
- `recovery/twrp-12.1/` contains the TWRP device configuration; `recovery/twrp-build-workarounds/` contains build workarounds.
- `prebuilt/zImage` and the six board DTBs are compiled Linux 3.17 build inputs from the separately published prebuilt kernel artifact. They are not kernel source.
- `prebuilt-4.19/` holds an experimental PXA1088 Linux 4.19.325 zImage, six matching DTBs, and six matching `.ko` modules. Set `DEGASWIFI_KERNEL_419=true` for a build that selects those files together. The default remains the 3.17 prebuilt.
- The related kernel repository contains an experimental Linux 4.19 port patch, configuration, and a Git bundle that depends on an upstream base commit. It does not contain the complete kernel source tree.

These sources and kernel artifacts have not been boot-tested on an SM-T230. Treat the port as experimental.

## XDA hardware reference

The [XDA LineageOS 14.1 bring-up thread](https://xdaforums.com/t/lineageos-7-1-2-12-01-2026-wip-booting-sm-t230nu.4808079/) reports a beta boot on SM-T230NU with Android 7.1.2 and Linux 3.10. Its [device tree](https://github.com/The-Anomalist/device_degaswifi/tree/nougat-7.1.2-bringup), [kernel source](https://github.com/The-Anomalist/SM-T230NU/tree/nougat-7.1.2-bringup), and [PXA1088 boot/DTB tools](https://github.com/The-Anomalist/hardware_marvell/tree/nougat-7.1.2-bringup/pxa1088-mkbootimg) are useful hardware references. They target a different Android and kernel generation, so the thread does not validate this LineageOS 24 / Linux 3.17 prebuilt configuration or the separate experimental Linux 4.19 kernel work.

The reference device tree accepts `degas`, `degaswifi`, `SM-T230`, and `SM-T230NU` as OTA device identities. This tree now uses the same aliases to prevent updater error 7 when recovery reports a different supported name.

The reference build creates a PXA1088 `PXA-DT` table from six board-revision DTBs and packs it into the Android boot header's DT field. `bootimg/pack_degas_boot.py` now follows that table/header layout and no longer requires a local `boot-template.img`. It checks the six Wi-Fi platform/revision IDs while assembling boot and recovery images. This removes the missing-template dependency, but does not prove that the current 3.17 kernel and DTBs boot; they have not been tested on an SM-T230.
