#!/usr/bin/env bash
set -euo pipefail

# Initialize and sync Evolution X Android 14 (UDC) GSI source tree.
# Based on https://github.com/mytja/treble_evo (branch udc, Android 14).
#
# You can override with env vars:
#   WORKDIR=/path/to/bigdisk/src ./scripts/init-sync.sh

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKDIR="${WORKDIR:-$ROOT_DIR/src}"

mkdir -p "$WORKDIR"
cd "$WORKDIR"

echo "==> Init repo in $WORKDIR (Evolution X A14 / udc)"
if [[ ! -d .repo ]]; then
  repo init --depth=1 -u https://github.com/Evolution-X/manifest -b udc
  # Local manifest for treble/GSI dependencies (mytja's evo-udc manifest)
  git clone https://github.com/mytja/treble_manifest.git -b evo-udc .repo/local_manifests
else
  echo ".repo already exists, skipping init"
fi

echo "==> Syncing sources (tens of GB, takes a while)"
repo sync -c --force-sync --no-clone-bundle --no-tags -j"$(nproc --all)"

# LFS objects (webview etc.)
repo forall -c 'git lfs install && git lfs pull && git lfs checkout' || true

echo "==> Source synced."
echo "Next: apply patches (see README) then run ./scripts/apply-customizations.sh"
