#!/usr/bin/env bash
# Runs inside the ISO's filesystem, called by build-iso.sh. Not for your PC.
set -euo pipefail
repo=/opt/dumoos
. "$repo/scripts/lib.sh"

# The image lists the install disc as a package source. It is not there during
# the build, so set it aside and put it back afterwards.
disc=/etc/apt/sources.list.d/cdrom.sources
[ ! -f "$disc" ] || mv "$disc" /opt/cdrom.sources

apt_get update
"$repo/scripts/install.sh"

# Put the apps on the ISO, so installing works without internet.
flatpak remote-add --system --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo
while read -r app; do
    log "preloading $app"
    flatpak install --system --noninteractive flathub "$app" </dev/null
done < <(read_list "$repo/packages/flatpaks.txt")

# Installer: same password rule as the installed system, DumoOS name, and the
# "minimal install" choice must not remove Disk Management.
modules=/etc/calamares/modules
sed -i -e 's/minLength: 8$/minLength: 10/' -e 's/- minlen=8$/- minlen=10/' "$modules/users.conf"
grep -q 'minlen=10' "$modules/users.conf" || die "installer password rule not set"
sed -i 's/ partitionmanager / /' "$modules/pkgselect_context.conf"
! grep -q ' partitionmanager ' "$modules/pkgselect_context.conf" || die "minimal install still removes partitionmanager"
"$repo/scripts/installer-fixes.sh"
branding=/etc/calamares/branding/kubuntu/branding.desc
sed -i -E 's/^( +(productName|shortProductName|versionedName|bootloaderEntryName): +).*/\1DumoOS/;
           s/^( +shortVersionedName: +).*/\1DumoOS 26.04/' "$branding"
grep -q 'productName: *DumoOS' "$branding" || die "installer name not set"

# Installer pictures, slides and links.
brand=/etc/calamares/branding/kubuntu
install -m 644 "$repo/config/branding/logo.svg" "$brand/dumoos.svg"
install -m 644 "$repo/config/live/show.qml" "$brand/show.qml"
sed -i -E 's/^( +(productLogo|productIcon|productWelcome): +).*/\1"dumoos.svg"/;
           s#^( +(productUrl|supportUrl): +).*#\1https://github.com/HDumo/DumoOS#' "$branding"
grep -q 'productLogo: *"dumoos.svg"' "$branding" || die "installer logo not set"
# No donation or release-note buttons: they lead to Kubuntu, not DumoOS.
welcome=/etc/calamares/modules/welcome.conf
sed -i -E 's/^(showDonateUrl|showReleaseNotesUrl):.*/\1: false/' "$welcome"
grep -q '^showDonateUrl: false' "$welcome" || die "could not hide the Donate button"
# The second entry is for people who prepare PCs for others, so label it.
rename_entry() {
    [ ! -f "$1" ] || sed -i -E "s/^Name(\[[^]]*\])?=.*/Name\1=$2/" "$1"
}
rename_entry /usr/share/applications/kubuntu-calamares.desktop "Install DumoOS"
rename_entry /usr/share/applications/calamares-launch-oem.desktop "Install DumoOS (OEM mode)"

# The first screen of the USB stick: our own, in place of Kubuntu's.
install -m 755 "$repo/config/live/dumoos-live-prompt" /usr/local/bin/dumoos-live-prompt
starter=/usr/libexec/start-kubuntu-live-env
sed -i 's/kubuntu-installer-prompt;$/\/usr\/local\/bin\/dumoos-live-prompt;/' "$starter"
grep -q dumoos-live-prompt "$starter" || die "live welcome screen not replaced"

[ ! -f /opt/cdrom.sources ] || mv /opt/cdrom.sources "$disc"
apt_get clean
rm -rf /var/lib/apt/lists
mkdir -p /var/lib/apt/lists/partial
