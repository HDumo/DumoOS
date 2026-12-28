#!/usr/bin/env bash
# Report whether each part of DumoOS is in place. Exits 1 if anything is missing.
repo=$(dirname "$(cd "$(dirname "$(readlink -f "$0")")" && pwd)")
. "$repo/scripts/lib.sh"
DUMO_LAYOUT=11 DUMO_STEAM=1 DUMO_MSFONTS=0
[ -f /etc/dumoos.conf ] && . /etc/dumoos.conf

failures=0 pending=0
ok()   { printf 'PASS  %s\n' "$1"; }
bad()  { printf 'FAIL  %s\n' "$1"; failures=$((failures + 1)); }
wait_for() { printf 'WAIT  %s (installed on first boot)\n' "$1"; pending=$((pending + 1)); }
check() { local name=$1; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi; }
installed() { [ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" = installed ]; }

while read -r package; do
    check "package $package" installed "$package"
done < <(read_list "$repo/packages/install.txt")
while read -r package; do
    check "package $package removed" eval "! installed $package"
done < <(read_list "$repo/packages/remove.txt")
[ "$DUMO_STEAM" = 1 ] && check "package steam-installer" installed steam-installer
[ "$DUMO_MSFONTS" = 1 ] && check "Microsoft fonts" installed ttf-mscorefonts-installer

theme=/usr/share/plasma/look-and-feel/org.dumoos.desktop
check "DumoOS theme" test -f "$theme/contents/layouts/org.kde.plasma.desktop-layout.js"
check "taskbar style $DUMO_LAYOUT" grep -q "style = \"$DUMO_LAYOUT\"" \
    "$theme/contents/layouts/org.kde.plasma.desktop-layout.js"
check "theme is the default" grep -q '^LookAndFeelPackage=org.dumoos.desktop' /etc/xdg/kdeglobals
check "wallpaper" test -f /usr/share/wallpapers/dumoos.svg
for face in /usr/share/sddm/themes/kubuntu/faces/.face.icon /usr/share/sddm/faces/.face.icon; do
    [ -f "$face" ] && check "sign-in picture $face" cmp -s /etc/skel/.face "$face"
done
check "Win+Shift+S shortcut" grep -q '^X-KDE-Shortcuts=Meta+Shift+S' \
    /usr/local/share/kglobalaccel/org.kde.spectacle.desktop
check "Ctrl+Shift+Esc shortcut" grep -q '^X-KDE-Shortcuts=Ctrl+Shift+Esc' \
    /usr/local/share/kglobalaccel/org.kde.plasma-systemmonitor.desktop
check ".exe files open in Bottles" grep -q 'com.usebottles.bottles' /etc/xdg/mimeapps.list
check "first-boot timer enabled" test -L /etc/systemd/system/timers.target.wants/dumoos-first-boot.timer

check "Delete in right-click menu" grep -q '^ShowDeleteCommand=true' /etc/xdg/kdeglobals
check "Control Panel menu" test -f /etc/xdg/menus/applications-merged/dumoos.menu
check "Control Panel launcher" test -f /usr/local/share/applications/dumoos-control-panel.desktop
admin_only() { [ "$(stat -c '%a %G' "$1")" = "750 sudo" ]; }
while IFS='|' read -r id _ _ program _; do
    case $id in ''|'#'*) continue ;; esac
    check "admin only: $id" admin_only "/usr/local/lib/dumoos/admin/$id"
    [ "$program" = - ] || check "admin only: $program" admin_only "$program"
done < "$repo/config/control-panel/admin.list"

check "firewall enabled" grep -q '^ENABLED=yes' /etc/ufw/ufw.conf
check "firewall refuses incoming" grep -q '^DEFAULT_INPUT_POLICY="DROP"' /etc/default/ufw
check "firewall starts at boot" systemctl is-enabled ufw
check "AppArmor starts at boot" systemctl is-enabled apparmor
check "automatic security updates" grep -q 'Unattended-Upgrade "1"' /etc/apt/apt.conf.d/20auto-upgrades
check "daily Flatpak updates" test -L /etc/systemd/system/timers.target.wants/dumoos-flatpak-update.timer
check "kernel hardening" test -f /etc/sysctl.d/90-dumoos.conf
check "sudo rules" test -f /etc/sudoers.d/90-dumoos
check "screen locks when idle" grep -q '^Autolock=true' /etc/xdg/kscreenlockerrc
check "new home folders are private" grep -q '^HOME_MODE[[:space:]]*0700' /etc/login.defs

check "DumoOS logo" test -f /usr/share/pixmaps/dumoos.svg
check "system is named DumoOS" grep -q '^PRETTY_NAME="DumoOS' /usr/lib/os-release
check "File Explorer name" grep -q '^Name=File Explorer' /usr/local/share/applications/org.kde.dolphin.desktop
check "Settings name" grep -q '^Name=Settings' /usr/local/share/applications/systemsettings.desktop
check "desktop icons for new users" test -f /etc/skel/Desktop/this-pc.desktop
check "Win+R runs commands" grep -q '^X-KDE-Shortcuts=.*Meta+R' /usr/local/share/kglobalaccel/org.kde.krunner.desktop
check "Paint name" grep -q '^Name=Paint' /usr/local/share/applications/org.kde.kolourpaint.desktop

# These depend on choices made when Ubuntu was installed, so they only warn.
warn() { printf 'WARN  %s\n' "$1"; }
if ! lsblk -rno TYPE 2>/dev/null | grep -qx crypt; then
    warn "disk is not encrypted (choose encryption when installing)"
fi
if command -v mokutil >/dev/null && ! mokutil --sb-state 2>/dev/null | grep -q 'SecureBoot enabled'; then
    warn "Secure Boot is not enabled (turn it on in the firmware settings)"
fi

while read -r app; do
    if command -v flatpak >/dev/null && flatpak info --system "$app" >/dev/null 2>&1; then
        ok "app $app"
    elif [ -f /var/lib/dumoos/first-boot.done ]; then
        bad "app $app"
    else
        wait_for "app $app"
    fi
done < <(read_list "$repo/packages/flatpaks.txt")

printf '\n%d failed, %d waiting\n' "$failures" "$pending"
[ "$failures" -eq 0 ]
