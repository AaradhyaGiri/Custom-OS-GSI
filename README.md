# EvoX-Pixel A14 GSI (arm32_binder64 / a64) - Build Project

This project scaffolds a **vanilla Android 14 (API 34) Evolution X-based GSI** tailored to your request:

- **Target:** `arm32-binder64` (a64) - lighter userspace, 64-bit binder
- **Variant:** Vanilla (no GApps), no Magisk
- **Base:** Evolution X (Android 14) GSI lineage (Pixel-like UI/features)
- **UI/AOD:** Pixel-like UI & AOD styling/config
- **Animations:** HyperOS-*inspired* animation tuning (approximate, not a 1:1 copy; Xiaomi assets are proprietary)
- **Extra:** Split "Control Center" style shade (controls on one side, notifications on the other) via overlay/config (see notes)

> **Important:** A full Android GSI build cannot be completed on a small disk. Expect **~250-400 GB** free space, **16 GB+ RAM** (32 GB recommended), and several hours. This folder gives you a ready-to-run build setup + customization overlays/patches to run on a suitable machine/VM.

## What "arm32 binder64 (a64)" means
- **a64** = 32-bit ARM userspace with 64-bit binder. This produces smaller images than full arm64.
- Common GSI image names: `system-arm32_binder64-ab-vanilla.img` (or `a64_bvN` / `a64_bgN` depending on partition style).
- **Partition style:** pick the image that matches your device:
  - `b...` = A/B (system-as-root / modern devices) -> e.g. `a64_bgN` / `arm32_binder64-ab`
  - `a...` = A-only (older devices)
  - `vN` = vanilla, `gN` = gapps, `N` = no-superuser
- If you are unsure: most Treble devices launched with Android 9+ are A/B. Check with `getprop ro.build.ab_update`.

## Prerequisites (Ubuntu/Debian host)
- Ubuntu 22.04/24.04 recommended (x86_64)
- 250-400 GB free disk
- 16+ GB RAM + swap (32 GB recommended)
- Fast, stable internet

## Quick start
```bash
# 1) Install deps
./scripts/setup.sh

# 2) Initialize + sync source (this downloads tens of GB)
./scripts/init-sync.sh

# 3) Apply customizations (overlays/patches)
./scripts/apply-customizations.sh

# 4) Build (a64 / arm32-binder64, vanilla)
./scripts/build.sh a64 vanilla ab
```

Artifacts will appear under the build output (see script output). The main image is typically:
`out/target/product/tdgsi_a64_ab/system.img` (name may vary by tree) - compress to `.xz` for flashing.

## Build variants
- `./scripts/build.sh a64 vanilla ab`   -> arm32-binder64, A/B, vanilla (recommended default)
- `./scripts/build.sh a64 vanilla a`    -> arm32-binder64, A-only, vanilla

## Customizations included

### 0) Custom boot animation (ASG OS)
- A custom boot animation showing **"ASG OS"** (glowing cyan ring, modern/minimal look).
- Source/assets: `branding/bootanimation/` (frames + `desc.txt`)
- Packaged zip: `branding/bootanimation.zip` (720x1280, 30fps)
- Preview frame: `branding/bootanimation-preview.png`
- Installed automatically by `scripts/apply-customizations.sh` into common GSI tree locations.

### 1) HyperOS-inspired animations (approximate)
Implemented as framework overlay/resource tuning (stable, no proprietary blobs):
- Snappier-but-smooth transition scales and durations
- Adjusted activity/open/close animation curves toward a spring-like feel
- Reduced motion jank by keeping durations consistent

Files: `overlays/frameworks-base/res/values/` and `overlays/frameworks-base/res/anim/` (see `overlays/`).
These are meant to be copied into the build tree's device/phh overlay or built as an RRO overlay.

> Note: This mimics the *feel* (responsiveness/smoothness) but is not a 1:1 copy of HyperOS animations.

### 2) Pixel-like UI & AOD
- Pixel-style UI defaults (rounded UI, Pixel accent/fonts defaults where available)
- AOD enabled by default (where device supports doze/AOD hardware)
- EvoX base already provides Pixel-like features; config keeps it vanilla (no GApps)

Files: `overlays/frameworks-base/res/values/config_pixel_aod.xml`, `overlays/systemui/`.

### 3) Split Control Center (controls one side, notifications other side)
This project enables the A14 split-shade behavior so notifications and quick settings are separated (side-by-side in landscape / split style), which matches the "controls on one side, notifications on the other" layout.

- Overlay: `overlays/systemui/res/values/config_split_shade.xml` sets `config_use_split_notification_shade=true`.
- Notes/patch: `patches/README-split-shade.md` explains how to force/tune it for portrait if your target tree supports it (some trees expose a toggle; others need a small SystemUI config/flag change).

**Reality check:** On stock A14 the split shade is primarily landscape/large-screen. To get a HyperOS-like always-split control center on phones, a SystemUI patch or a ROM feature toggle is needed; the included patch notes cover the stable options. The build remains stable either way.

## Flashing (generic)
1. Unlock bootloader and have a working Treble-compatible device (Project Treble, Android 9+ vendor).
2. Reboot to fastboot.
3. For A/B devices: `fastboot flash system system.img` (or use fastbootd `fastboot reboot fastboot` then flash).
4. Wipe data if coming from different ROM (recommended): `fastboot -w` (or factory reset from recovery).
5. Reboot.

**Backup your data first.** GSI compatibility depends on your device vendor implementation.

## Notes / Stability
- Vanilla build (no GApps) - you can sideload a minimal GApps package later if desired, but you asked for vanilla.
- No Magisk baked in.
- Keep changes overlay-based where possible for stability.
- If a device-specific bug occurs, check TrebleDroid/PHH issue trackers for your vendor.

## Source / Credits
- Evolution X: https://evolution-x.org/
- TrebleDroid / PHH Treble: https://github.com/TrebleDroid
- Community EvoX GSI builder reference: https://github.com/ponces/treble_build_evo
- phhusson (treble_experimentations): https://github.com/phhusson/treble_experimentations

This scaffold is a build aid; verify and comply with licenses of all upstream projects.
