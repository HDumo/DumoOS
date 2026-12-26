#!/usr/bin/env bash
# System-wide desktop defaults. New accounts get them at first login.
set -euo pipefail
repo=$1
. "$repo/scripts/lib.sh"

theme=/usr/share/plasma/look-and-feel/org.dumoos.desktop
kubuntu=/usr/share/plasma/look-and-feel/org.kubuntu.desktop
[ -f "$kubuntu/contents/defaults" ] || die "Kubuntu theme not found; start from Kubuntu"

install -d "$theme/contents/layouts"
install -m 644 "$repo/config/layout/metadata.json" "$theme/metadata.json"
# Keep Kubuntu's colours and icons; only the layout is ours.
install -m 644 "$kubuntu/contents/defaults" "$theme/contents/defaults"
sed "s/@STYLE@/$DUMO_LAYOUT/" "$repo/config/layout/layout.js" \
    > "$theme/contents/layouts/org.kde.plasma.desktop-layout.js"
install -m 644 "$repo/config/wallpaper/dumoos.svg" /usr/share/wallpapers/dumoos.svg
install -m 755 "$repo/config/dumoos-apply-look" /usr/local/bin/dumoos-apply-look

set_key() { kwriteconfig6 --file "/etc/xdg/$1" --group "$2" --key "$3" "$4"; }
set_key kdeglobals KDE LookAndFeelPackage org.dumoos.desktop
set_key kdeglobals KDE SingleClick false
# Right-click menus get a permanent Delete next to Move to Trash.
set_key kdeglobals KDE ShowDeleteCommand true

# Windows shortcuts. Plasma takes an app's default shortcuts from the desktop
# file in share/kglobalaccel, so we put edited copies under /usr/local, which
# takes priority. Win+E, Win+D, Win+L, Win+V, Win+arrows and Alt+Tab already match.
install -d /usr/local/share/kglobalaccel
override_shortcut() { # file, desktop-file section, shortcuts
    local target=/usr/local/share/kglobalaccel/$1
    sed -i "/^\[$2\]\$/,/^\[/ s/^X-KDE-Shortcuts=.*/X-KDE-Shortcuts=$3/" "$target"
    grep -qxF "X-KDE-Shortcuts=$3" "$target" || die "could not set shortcut in $1"
}
for app in org.kde.spectacle.desktop org.kde.plasma-systemmonitor.desktop org.kde.krunner.desktop; do
    # Start from the packaged file each time, so updates are picked up on a rerun.
    install -m 644 "/usr/share/kglobalaccel/$app" /usr/local/share/kglobalaccel/
done
# Win+Shift+S selects a screen region; Print Screen opens the screenshot tool.
override_shortcut org.kde.spectacle.desktop 'Desktop Entry' 'Print'
override_shortcut org.kde.spectacle.desktop 'Desktop Action RectangularRegionScreenShot' 'Meta+Shift+S,Meta+Shift+Print'
# Ctrl+Shift+Esc opens the task manager.
override_shortcut org.kde.plasma-systemmonitor.desktop 'Desktop Entry' 'Ctrl+Shift+Esc,Meta+Esc'
# Win+R runs a command and Win+S searches, so screen recording gives up Win+R.
override_shortcut org.kde.spectacle.desktop 'Desktop Action RecordRegion' 'Meta+Shift+R'
override_shortcut org.kde.krunner.desktop 'Desktop Entry' 'Alt+Space,Alt+F2,Search,Meta+R,Meta+S'
# Search opens in the middle of the screen, not along the top edge.
set_key krunnerrc General FreeFloating true
# Win+Tab opens Task View, as well as Plasma's own Win+W.
set_key kglobalshortcutsrc kwin Overview "$(printf 'Meta+W\tMeta+Tab,Meta+W,Toggle Overview')"
# Num Lock on at the desktop, as on Windows.
set_key kcminputrc Keyboard NumLock 0
