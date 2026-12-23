#!/usr/bin/env bash
# Build the DumoOS install ISO from the official Kubuntu 26.04 ISO.
#   sudo scripts/build-iso.sh KUBUNTU.iso DumoOS.iso [work-folder]
# Needs about 35 GB free, internet, xorriso and squashfs-tools.
set -euo pipefail

here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
repo=$(dirname "$here")
. "$here/lib.sh"

require_root
[ $# -ge 2 ] || die "usage: build-iso.sh KUBUNTU.iso DumoOS.iso [work-folder]"
input=$(readlink -f "$1")
output=$(readlink -m "$2")
work=${3:-$(dirname "$output")/dumoos-build}
for tool in xorriso unsquashfs mksquashfs unshare; do
    command -v "$tool" >/dev/null || die "missing tool: $tool"
done
[ -f "$input" ] || die "no such file: $input"
# Only ever work in a folder this script made, so nothing else gets deleted.
[ ! -e "$work" ] || die "work folder already exists, remove it first: $work"
mkdir -p "$work"
work=$(readlink -f "$work")
root=$work/root

log "extracting the Kubuntu filesystem"
xorriso -osirrox on -indev "$input" \
    -extract /casper/filesystem.squashfs "$work/original.squashfs" \
    -extract /boot/grub/grub.cfg "$work/grub.cfg" \
    -extract /md5sum.txt "$work/md5sum.txt"
chmod u+w "$work/grub.cfg" "$work/md5sum.txt"
unsquashfs -no-progress -d "$root" "$work/original.squashfs"
rm -f "$work/original.squashfs"

log "installing DumoOS into it"
mkdir -p "$root/opt/dumoos"
cp -R "$repo/scripts" "$repo/packages" "$repo/config" "$repo/tests" "$root/opt/dumoos/"
chown -R root:root "$root/opt/dumoos"
# Stop package installs from starting services.
printf '#!/bin/sh\nexit 101\n' > "$root/usr/sbin/policy-rc.d"
chmod 755 "$root/usr/sbin/policy-rc.d"
# Lend the build machine's network settings, then put the originals back.
mv "$root/etc/resolv.conf" "$work/resolv.conf.original"
cp -L /etc/resolv.conf "$root/etc/resolv.conf"

# The mounts live in a private namespace and vanish when it exits.
unshare --mount --pid --fork bash -euc '
    root=$1
    mount --make-rprivate /
    # Flatpak needs the new root to be a mount point of its own.
    mount --bind "$root" "$root"
    mount -t proc proc "$root/proc"
    mount --rbind /dev "$root/dev"
    mount --rbind /sys "$root/sys"
    mount -t tmpfs tmpfs "$root/run"
    mount -t tmpfs tmpfs "$root/tmp"
    # Start from a clean environment, so nothing from the build machine leaks in.
    clean=(PATH=/usr/sbin:/usr/bin:/sbin:/bin HOME=/root LANG=C.UTF-8
           DEBIAN_FRONTEND=noninteractive)
    for name in http_proxy https_proxy no_proxy; do
        [ -z "${!name:-}" ] || clean+=("$name=${!name}")
    done
    exec chroot "$root" /usr/bin/env -i "${clean[@]}" /opt/dumoos/scripts/iso-customize.sh
' build "$root"

rm -f "$root/usr/sbin/policy-rc.d" "$root/etc/resolv.conf"
mv "$work/resolv.conf.original" "$root/etc/resolv.conf"

log "compressing the new filesystem (this takes a while)"
mksquashfs "$root" "$work/filesystem.squashfs" -comp xz -b 131072 -no-progress
rm -rf "${work:?}/root"

sed -i 's/Try or Install Kubuntu/Try or Install DumoOS/; s/"Kubuntu (safe graphics)"/"DumoOS (safe graphics)"/' \
    "$work/grub.cfg"
printf 'DumoOS 26.04 (based on Kubuntu 26.04) amd64 %s\n' "$(date -u +%Y%m%d)" > "$work/info"
# The live system checks these sums at boot.
for pair in ./casper/filesystem.squashfs:filesystem.squashfs ./boot/grub/grub.cfg:grub.cfg; do
    path=${pair%%:*} file=${pair#*:}
    sum=$(md5sum "$work/$file" | cut -d' ' -f1)
    sed -i "s|^[0-9a-f]\{32\}  $path\$|$sum  $path|" "$work/md5sum.txt"
    grep -qF "$sum  $path" "$work/md5sum.txt" || die "could not update checksum for $path"
done

log "writing the ISO"
rm -f "$output"
# "replay" keeps the original BIOS, UEFI and Secure Boot setup.
xorriso -indev "$input" -outdev "$output" \
    -map "$work/filesystem.squashfs" /casper/filesystem.squashfs \
    -map "$work/grub.cfg" /boot/grub/grub.cfg \
    -map "$work/md5sum.txt" /md5sum.txt \
    -map "$work/info" /.disk/info \
    -volid DumoOS \
    -boot_image any replay
rm -rf "${work:?}"
log "done: $output"
