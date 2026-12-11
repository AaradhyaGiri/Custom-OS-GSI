#!/usr/bin/env bash
set -euo pipefail

# Install dependencies for building an Android 14 GSI (Ubuntu/Debian)
# Run as a user with sudo privileges.

if [[ "${EUID}" -eq 0 ]]; then
  echo "Do not run as root; run as a normal user with sudo."
  exit 1
fi

sudo apt-get update
sudo apt-get install -y \
  bc bison build-essential ccache curl flex g++-multilib gcc-multilib git git-lfs gnupg gperf \
  imagemagick lib32ncurses5-dev lib32readline-dev lib32z1-dev liblz4-tool libncurses5 libncurses5-dev \
  libsdl1.2-dev libssl-dev libwxgtk3.2-dev libxml2 libxml2-utils lzop pngcrush rsync schedtool \
  squashfs-tools xsltproc zip zlib1g-dev python3 python3-pip python-is-python3 repo openjdk-17-jdk \
  ca-certificates

# git lfs
git lfs install --skip-repo || true

# recommended git config for big repos
git config --global user.email "${GIT_EMAIL:-builder@example.com}" || true
git config --global user.name "${GIT_NAME:-GSI Builder}" || true

echo "Done. Make sure you have 250-400GB free disk before syncing/building."
