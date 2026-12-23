# shellcheck shell=bash
# Shared helpers, sourced by the other scripts.

log()  { printf '[dumoos] %s\n' "$*"; }
die()  { printf '[dumoos] ERROR: %s\n' "$*" >&2; exit 1; }

require_root() { [ "$(id -u)" -eq 0 ] || die "run this with sudo"; }

# True when we are inside an ISO build (chroot or nspawn) or anywhere without
# a running systemd, so services cannot start and Flatpak apps must wait.
is_image_build() {
    [ ! -d /run/systemd/system ] && return 0
    systemd-detect-virt --quiet --chroot 2>/dev/null && return 0
    [ "$(systemd-detect-virt --container 2>/dev/null)" = "systemd-nspawn" ]
}

# Print the entries of a list file, without comments and blank lines.
read_list() { sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$1"; }

apt_get() { DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=600 -y "$@"; }
