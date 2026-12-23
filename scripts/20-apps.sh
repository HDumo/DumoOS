#!/usr/bin/env bash
# Open Windows programs with Bottles. The apps themselves come from
# first-boot.sh, because Flatpak cannot install them inside an ISO build.
set -euo pipefail
repo=$1

install -d /etc/xdg
install -m 644 "$repo/config/xdg/mimeapps.list" /etc/xdg/mimeapps.list
