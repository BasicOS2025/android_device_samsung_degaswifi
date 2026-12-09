# Samsung Galaxy Tab 4 7.0 Wi-Fi (SM-T230 / degaswifi)

Unofficial LineageOS 24 device configuration and TWRP 12.1 configuration.

## Contents and kernel status

- The repository root contains the Android device configuration.
- `recovery/twrp-12.1/` contains the TWRP device configuration; `recovery/twrp-build-workarounds/` contains build workarounds.
- `prebuilt/zImage` and the six board DTBs are compiled Linux 3.17 build inputs from the separately published prebuilt kernel artifact. They are not kernel source.
- The related kernel repository contains an experimental Linux 4.19 port patch, configuration, and a Git bundle that depends on an upstream base commit. It does not contain the complete kernel source tree.

These sources and kernel artifacts have not been boot-tested on an SM-T230. Treat the port as experimental.
