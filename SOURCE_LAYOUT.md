# SM-T230 Degaswifi repository layout

The repository root contains the LineageOS 24 device configuration. `recovery/twrp-12.1/` contains the TWRP device configuration, and `recovery/twrp-build-workarounds/` contains build workarounds.

`prebuilt/zImage` and the six DTBs are compiled Linux 3.17 build inputs from the separately published kernel artifact. They are not source code. The boot-template image from the supplied archive is omitted.

The matching full kernel source tree is unavailable. A separate experimental Linux 4.19 patch, config, and incomplete Git bundle are included in the kernel repository; the bundle requires its upstream base commit. Neither kernel path has been boot-tested on an SM-T230.
