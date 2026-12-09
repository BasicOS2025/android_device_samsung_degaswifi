# Samsung Galaxy Tab 4 7.0 Wi-Fi (SM-T230 / degaswifi)

Unofficial LineageOS 24 device configuration and TWRP 12.1 configuration.

## Contents and kernel status

- The repository root contains the Android device configuration.
- `recovery/twrp-12.1/` contains the TWRP device configuration; `recovery/twrp-build-workarounds/` contains build workarounds.
- `prebuilt/zImage` and the six board DTBs are compiled Linux 3.17 build inputs from the separately published prebuilt kernel artifact. They are not kernel source.
- The related kernel repository contains an experimental Linux 4.19 port patch, configuration, and a Git bundle that depends on an upstream base commit. It does not contain the complete kernel source tree.

These sources and kernel artifacts have not been boot-tested on an SM-T230. Treat the port as experimental.

## XDA hardware reference

The [XDA LineageOS 14.1 bring-up thread](https://xdaforums.com/t/lineageos-7-1-2-12-01-2026-wip-booting-sm-t230nu.4808079/) reports a beta boot on SM-T230NU with Android 7.1.2 and Linux 3.10. Its [device tree](https://github.com/The-Anomalist/device_degaswifi/tree/nougat-7.1.2-bringup), [kernel source](https://github.com/The-Anomalist/SM-T230NU/tree/nougat-7.1.2-bringup), and [PXA1088 boot/DTB tools](https://github.com/The-Anomalist/hardware_marvell/tree/nougat-7.1.2-bringup/pxa1088-mkbootimg) are useful hardware references. They target a different Android and kernel generation, so the thread does not validate this LineageOS 24 / Linux 4.19 experiment.

The reference device tree accepts `degas`, `degaswifi`, `SM-T230`, and `SM-T230NU` as OTA device identities. This tree now uses the same aliases to prevent updater error 7 when recovery reports a different supported name.

The reference build creates a PXA1088 DTB table from six board-revision DTBs and packs it with a dedicated boot-image tool. This tree's current packer still requires `prebuilt/boot-template.img`, which is not included here; boot and recovery image generation needs that locally supplied stock template or a validated replacement packer before the source tree is self-contained.
