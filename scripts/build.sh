#!/usr/bin/env bash
set -euo pipefail

# Build EvoX A14 GSI (mytja/treble_evo style tree)
# Usage: ./scripts/build.sh [arch] [variant] [partition]
#   arch:      a64 | arm64 | arm   (default: a64 = arm32-binder64, lighter)
#   variant:   vanilla | gapps     (default: vanilla)
#   partition: ab | a              (default: ab)
#
# Examples:
#   ./scripts/build.sh a64 vanilla ab
#   ./scripts/build.sh a64 vanilla a

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKDIR="${WORKDIR:-$ROOT_DIR/src}"

ARCH="${1:-a64}"
VARIANT="${2:-vanilla}"
PARTITION="${3:-ab}"

if [[ ! -d "$WORKDIR/build" ]]; then
  echo "Source tree not found in $WORKDIR. Run ./scripts/init-sync.sh first."
  exit 1
fi

cd "$WORKDIR"

export USE_CCACHE=1
export CCACHE_EXEC=/usr/bin/ccache || true
export CCACHE_COMPRESS=1
ccache -M 50G -F 0 || true

case "$ARCH" in
  a64)   T_ARCH="a64" ;;   # arm32 userspace + 64-bit binder (lighter)
  arm64) T_ARCH="arm64" ;;
  arm)   T_ARCH="arm" ;;
  *) echo "Unknown arch: $ARCH (use a64|arm64|arm)"; exit 1 ;;
esac

case "$VARIANT" in
  vanilla) T_VAR="v" ;;
  gapps)   T_VAR="g" ;;
  *) echo "Unknown variant: $VARIANT (use vanilla|gapps)"; exit 1 ;;
esac

case "$PARTITION" in
  ab) T_PART="b" ;;  # A/B
  a)  T_PART="a" ;;  # A-only
  *) echo "Unknown partition: $PARTITION (use ab|a)"; exit 1 ;;
esac

# N = no superuser (per request)
TARGET="treble_${T_ARCH}_${T_PART}${T_VAR}N-userdebug"

echo "==> Building target: $TARGET (arch=$ARCH variant=$VARIANT partition=$PARTITION)"

source build/envsetup.sh

if ! lunch "$TARGET"; then
  echo ""
  echo "Lunch failed for $TARGET. Common targets in this tree:"
  echo "  treble_a64_bvN-userdebug   (a64, A/B, vanilla)  <-- recommended for you"
  echo "  treble_a64_bgN-userdebug   (a64, A/B, gapps)"
  echo "  treble_arm64_bvN-userdebug (arm64, A/B, vanilla)"
  echo "Check device/phh/treble for generated targets."
  exit 1
fi

make systemimage -j"$(nproc --all)"

echo "==> Build finished. system.img is under: out/target/product/*/system.img"
echo "Compress: xz -9 -T0 -v -z out/target/product/*/system.img"
