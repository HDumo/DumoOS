#!/usr/bin/env bash
# Add and remove Ubuntu packages.
set -euo pipefail
repo=$1
. "$repo/scripts/lib.sh"

apt_get install software-properties-common
for component in universe restricted multiverse; do
    add-apt-repository -y -n "$component" >/dev/null
done
if [ "$DUMO_STEAM" = 1 ]; then
    dpkg --add-architecture i386
fi
apt_get update

mapfile -t packages < <(read_list "$repo/packages/install.txt")
[ "$DUMO_STEAM" = 1 ] && packages+=(steam-installer)
if [ "$DUMO_MSFONTS" = 1 ]; then
    echo 'ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true' \
        | debconf-set-selections
    packages+=(ttf-mscorefonts-installer)
fi
apt_get install "${packages[@]}"

mapfile -t unwanted < <(read_list "$repo/packages/remove.txt")
for package in "${unwanted[@]}"; do
    if dpkg -s "$package" >/dev/null 2>&1; then
        apt_get remove "$package"
    fi
done
