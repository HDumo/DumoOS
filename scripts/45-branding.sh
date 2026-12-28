#!/usr/bin/env bash
# The DumoOS name and logo, and Windows-style app names.
set -euo pipefail
repo=$1
. "$repo/scripts/lib.sh"
source=$repo/config/branding

install -m 644 "$source/logo.svg" /usr/share/pixmaps/dumoos.svg
install -d /usr/share/icons/hicolor/scalable/apps
install -m 644 "$source/logo.svg" /usr/share/icons/hicolor/scalable/apps/dumoos.svg

# Account picture for new users, in place of Kubuntu's gear.
install -m 644 "$source/logo.png" /etc/skel/.face
ln -sfn .face /etc/skel/.face.icon
# The sign-in screen cannot read home folders, so it shows a default picture:
# the theme's own if it has one, else the system's. Replace both.
for face in /usr/share/sddm/themes/kubuntu/faces/.face.icon /usr/share/sddm/faces/.face.icon; do
    [ -f "$face" ] || continue
    [ -n "$(dpkg-divert --list "$face")" ] \
        || dpkg-divert --local --rename --divert "$face.kubuntu" --add "$face"
    install -m 644 "$source/logo.png" "$face"
done

# Sign-in screen.
sddm=/usr/share/sddm/themes/kubuntu
if [ -d "$sddm" ]; then
    printf '[General]\nbackground=/usr/share/wallpapers/dumoos.svg\nlogo=/usr/share/pixmaps/dumoos.svg\nshowlogo=shown\n' \
        > "$sddm/theme.conf.user"
    chmod 644 "$sddm/theme.conf.user"
fi

# Start-up screen. dpkg-divert keeps our picture through package updates.
watermark=/usr/share/plymouth/themes/kubuntu-logo/watermark.png
if [ -f "$watermark" ]; then
    [ -n "$(dpkg-divert --list "$watermark")" ] \
        || dpkg-divert --local --rename --divert "$watermark.kubuntu" --add "$watermark"
    install -m 644 "$source/watermark.png" "$watermark"
    is_image_build || update-initramfs -u
fi

# System name, shown in "About this System". Updates rewrite it, so reapply.
install -d /usr/local/lib/dumoos
printf '#!/bin/sh\nsed -i %s /usr/lib/os-release\n' \
    "'s/^PRETTY_NAME=.*/PRETTY_NAME=\"DumoOS 26.04\"/'" > /usr/local/lib/dumoos/set-name
chmod 755 /usr/local/lib/dumoos/set-name
/usr/local/lib/dumoos/set-name
printf 'DPkg::Post-Invoke { "[ ! -x /usr/local/lib/dumoos/set-name ] || /usr/local/lib/dumoos/set-name"; };\n' \
    > /etc/apt/apt.conf.d/99dumoos-name
printf '[General]\nLogoPath=/usr/share/pixmaps/dumoos.svg\nName=DumoOS\nUseOSReleaseVersion=false\nVersion=26.04\nWebsite=https://github.com/HDumo/DumoOS\n' \
    > /etc/xdg/kcm-about-distrorc

# The KDE welcome window introduces "Ubuntu", so do not show it.
# It opens when its version is newer than the one last seen.
printf '[General]\nLastSeenVersion=99.0.0\n' > /etc/xdg/plasma-welcomerc

# App names. A copy under /usr/local takes priority over the packaged file.
install -d /usr/local/share/applications
while IFS='|' read -r app name; do
    case $app in ''|'#'*) continue ;; esac
    original=/usr/share/applications/$app.desktop
    [ -f "$original" ] || continue
    target=/usr/local/share/applications/$app.desktop
    awk -v name="$name" '
        /^\[/ { main = ($0 == "[Desktop Entry]"); print
                if (main) print "Name=" name
                next }
        main && /^(Name|GenericName)(\[[^]]*\])?=/ { next }
        { print }' "$original" > "$target"
    chmod 644 "$target"
done < "$source/apps.list"

# Taskbar buttons and Start menu favourites.
install -m 644 "$source/dumoos-search.desktop" "$source/dumoos-taskview.desktop" \
    /usr/local/share/applications/
printf '[General]\nPrepend=%s\nIgnoreDefaults=true\n' \
    'org.kde.dolphin.desktop;preferred://browser;org.kde.discover.desktop;dumoos-control-panel.desktop;systemsettings.desktop;org.kde.kate.desktop;org.kde.kcalc.desktop;org.kde.kolourpaint.desktop;org.kde.spectacle.desktop;org.kde.konsole.desktop;' \
    > /etc/xdg/kicker-extra-favoritesrc

# Desktop icons for new accounts, in place of Kubuntu's web links.
install -d /etc/skel/Desktop
rm -f /etc/skel/Desktop/org.kubuntu.web.home.desktop \
      /etc/skel/Desktop/org.kfocus.web.howtos.desktop
install -m 644 "$source/this-pc.desktop" "$source/recycle-bin.desktop" /etc/skel/Desktop/
