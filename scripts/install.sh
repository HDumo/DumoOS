#!/usr/bin/env bash
# Turn a Kubuntu 26.04 system (installed, or inside Cubic) into DumoOS.
# Safe to run more than once.
#
# Options (environment variables):
#   DUMO_LAYOUT=11|10   centred (Windows 11 style) or left (Windows 10) taskbar
#   DUMO_STEAM=1|0      install Steam
#   DUMO_MSFONTS=0|1    install Microsoft core fonts; 1 means you accept their licence
set -euo pipefail

here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
repo=$(dirname "$here")
. "$here/lib.sh"

require_root

. /etc/os-release
if [ "${ID:-}" != ubuntu ] || [ "${VERSION_ID:-}" != 26.04 ]; then
    [ "${DUMO_FORCE:-0}" = 1 ] || die "this expects Kubuntu 26.04 (set DUMO_FORCE=1 to try anyway)"
fi
dpkg -s plasma-desktop >/dev/null 2>&1 || die "KDE Plasma is not installed; start from Kubuntu"

export DUMO_LAYOUT=${DUMO_LAYOUT:-11}
export DUMO_STEAM=${DUMO_STEAM:-1}
export DUMO_MSFONTS=${DUMO_MSFONTS:-0}
case $DUMO_LAYOUT in 10|11) ;; *) die "DUMO_LAYOUT must be 10 or 11" ;; esac

for step in "$here"/[0-9][0-9]-*.sh; do
    log "running ${step##*/}"
    bash "$step" "$repo"
done

install -d /usr/local/lib/dumoos /var/lib/dumoos
install -m 644 "$here/lib.sh" "$repo/packages/flatpaks.txt" /usr/local/lib/dumoos/
install -m 755 "$here/first-boot.sh" /usr/local/lib/dumoos/
install -m 644 "$repo/config/systemd/dumoos-first-boot.service" \
               "$repo/config/systemd/dumoos-first-boot.timer" /etc/systemd/system/
printf 'DUMO_LAYOUT=%s\nDUMO_STEAM=%s\nDUMO_MSFONTS=%s\n' \
    "$DUMO_LAYOUT" "$DUMO_STEAM" "$DUMO_MSFONTS" > /etc/dumoos.conf

rm -f /var/lib/dumoos/first-boot.done
systemctl enable dumoos-first-boot.timer

if is_image_build; then
    log "image build: Flatpak apps and drivers will be installed on first boot"
else
    log "installing Flatpak apps and drivers (this downloads a few GB)"
    /usr/local/lib/dumoos/first-boot.sh
    log "done. Log out and in again. To restyle your existing account, run: dumoos-apply-look"
fi
