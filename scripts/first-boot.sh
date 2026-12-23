#!/usr/bin/env bash
# Downloads that need a running system. Exits non-zero if anything failed, and
# the systemd timer then tries again.
set -euo pipefail
here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
. "$here/lib.sh"
require_root

list=$here/flatpaks.txt
[ -f "$list" ] || list=$here/../packages/flatpaks.txt
failed=0

flatpak remote-add --system --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo

while read -r app; do
    log "installing $app"
    flatpak install --system --noninteractive --or-update flathub "$app" </dev/null \
        || { log "failed: $app"; failed=1; }
done < <(read_list "$list")

log "checking for hardware drivers"
ubuntu-drivers install || { log "driver install failed"; failed=1; }

[ "$failed" -eq 0 ] || die "some items failed; run this again when online"
install -d /var/lib/dumoos
touch /var/lib/dumoos/first-boot.done
