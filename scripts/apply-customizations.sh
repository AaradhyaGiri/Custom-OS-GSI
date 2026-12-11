#!/usr/bin/env bash
set -euo pipefail

# Apply TrebleDroid patches + our custom overlays to the synced source.
# Run after init-sync.sh.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKDIR="${WORKDIR:-$ROOT_DIR/src}"

if [[ ! -d "$WORKDIR/build" ]]; then
  echo "Source dir not found: $WORKDIR"
  echo "Run ./scripts/init-sync.sh first."
  exit 1
fi

cd "$WORKDIR"

# 1) Apply upstream treble patches (required for GSI bootability)
if [[ -d "$WORKDIR/patches" && -f "$WORKDIR/patches/apply-all.sh" ]]; then
  echo "==> Applying upstream treble patches"
  bash "$WORKDIR/patches/apply-all.sh" "$WORKDIR" || {
    echo "WARN: some patches failed. Resolve manually then re-run.";
  }
else
  echo "WARN: patches/apply-all.sh not found in source tree."
  echo "      Make sure the treble manifest was synced. You may need to clone patches manually."
fi

# 2) Generate device targets (mytja treble_evo style)
if [[ -d "$WORKDIR/device/phh/treble" && -f "$WORKDIR/device/mytja/evo/evo.mk" ]]; then
  echo "==> Generating PHH treble device configs"
  (cd "$WORKDIR/device/phh/treble" && bash generate.sh "$WORKDIR/device/mytja/evo/evo.mk")
fi

# 3) Install custom boot animation (ASG OS)
echo "==> Installing ASG OS boot animation"
BA_SRC="$ROOT_DIR/branding/bootanimation.zip"
if [[ -f "$BA_SRC" ]]; then
  INSTALLED=0
  for dest in \
    "$WORKDIR/vendor/lineage/prebuilt/common/bootanimation/bootanimation.zip" \
    "$WORKDIR/vendor/evolution/prebuilt/common/bootanimation/bootanimation.zip" \
    "$WORKDIR/vendor/evolution/bootanimation/bootanimation.zip" \
    "$WORKDIR/vendor/overlay/bootanimation.zip" \
    "$WORKDIR/system/media/bootanimation.zip" \
    "$WORKDIR/product/media/bootanimation.zip"; do
    if [[ -d "$(dirname "$dest")" ]]; then
      mkdir -p "$(dirname "$dest")"
      cp -v "$BA_SRC" "$dest"
      INSTALLED=1
    fi
  done
  # Fallback: place under device/phh/treble prebuilts (common in GSI trees)
  PHH_BOOT="$WORKDIR/device/phh/treble/prebuilt"
  if [[ -d "$WORKDIR/device/phh/treble" ]]; then
    mkdir -p "$PHH_BOOT"
    cp -v "$BA_SRC" "$PHH_BOOT/bootanimation.zip"
    # if a makefile exists, hint the user
    echo "Boot animation copied to $PHH_BOOT/bootanimation.zip"
    INSTALLED=1
  fi
  if [[ "$INSTALLED" -eq 0 ]]; then
    echo "WARN: No known bootanimation destination found. Copy branding/bootanimation.zip manually to your tree's bootanimation path."
  fi
else
  echo "WARN: $BA_SRC not found"
fi

# 3) Copy our overlays (framework + SystemUI)
echo "==> Applying custom overlays"
PHH_BASE_RES="$WORKDIR/device/phh/treble/overlay/frameworks/base/core/res/res"
if [[ -d "$PHH_BASE_RES" ]]; then
  mkdir -p "$PHH_BASE_RES/values" "$PHH_BASE_RES/anim"
  cp -v "$ROOT_DIR"/overlays/frameworks-base/res/values/*.xml "$PHH_BASE_RES/values/" 2>/dev/null || true
  cp -v "$ROOT_DIR"/overlays/frameworks-base/res/anim/*.xml "$PHH_BASE_RES/anim/" 2>/dev/null || true
  echo "Applied framework overlays to $PHH_BASE_RES"
else
  echo "WARN: $PHH_BASE_RES not found - copy overlays/frameworks-base/res/* manually."
fi

PHH_SYSUI_RES="$WORKDIR/device/phh/treble/overlay/frameworks/base/packages/SystemUI/res"
if [[ -d "$PHH_SYSUI_RES" ]]; then
  mkdir -p "$PHH_SYSUI_RES/values"
  cp -v "$ROOT_DIR"/overlays/systemui/res/values/*.xml "$PHH_SYSUI_RES/values/" 2>/dev/null || true
  echo "Applied SystemUI overlays to $PHH_SYSUI_RES"
else
  echo "WARN: $PHH_SYSUI_RES not found - copy overlays/systemui/res/values/* manually."
fi

echo "==> Done. Review patches/README-split-shade.md for the control-center note."
