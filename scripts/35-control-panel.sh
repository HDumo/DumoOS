#!/usr/bin/env bash
# A Windows-like Control Panel with an administrator-only Administrative Tools
# folder. It is a Start menu category, also shown as a folder of icons.
set -euo pipefail
repo=$1
. "$repo/scripts/lib.sh"
source=$repo/config/control-panel

apps=/usr/local/share/applications
dirs=/usr/local/share/desktop-directories
wrappers=/usr/local/lib/dumoos/admin
install -d "$apps" "$dirs" "$wrappers" /etc/xdg/menus/applications-merged
# Remove the previous run's entries, in case the lists got shorter.
rm -f /usr/local/share/applications/dumoos-cp-*.desktop \
      /usr/local/share/applications/dumoos-admin-*.desktop
find /usr/local/lib/dumoos/admin -maxdepth 1 -type f -delete

entry() { # file, name, icon, command, category, extra line
    printf '[Desktop Entry]\nType=Application\nName=%s\nIcon=%s\nExec=%s\nCategories=%s;\n%s\n' \
        "$2" "$3" "$4" "$5" "${6:-}" > "$apps/$1"
    chmod 644 "$apps/$1"
}
folder() { # file, name, icon
    printf '[Desktop Entry]\nType=Directory\nName=%s\nIcon=%s\n' "$2" "$3" > "$dirs/$1"
    chmod 644 "$dirs/$1"
}
restrict() { # program: only root and the sudo group may run it
    [ -e "$1" ] || die "admin tool not installed: $1"
    # dpkg remembers this, so updates do not undo it.
    dpkg-statoverride --list "$1" >/dev/null \
        || dpkg-statoverride --update --add root sudo 0750 "$1"
}

folder dumoos-control-panel.directory "Control Panel" preferences-system
folder dumoos-admin-tools.directory "Administrative Tools" system-run
install -m 644 "$source/dumoos.menu" /etc/xdg/menus/applications-merged/dumoos.menu

while IFS='|' read -r id name icon command; do
    case $id in ''|'#'*) continue ;; esac
    entry "dumoos-cp-$id.desktop" "$name" "$icon" "$command" X-DumoOS-ControlPanel
done < "$source/settings.list"

# The task manager is for everyone, as in Windows.
entry dumoos-cp-task-manager.desktop "Task Manager" utilities-system-monitor \
    plasma-systemmonitor X-DumoOS-AdminTools

while IFS='|' read -r id name icon program command; do
    case $id in ''|'#'*) continue ;; esac
    # Standard users cannot execute the wrapper, so TryExec hides the entry.
    printf '#!/bin/sh\nexec %s "$@"\n' "$command" > "$wrappers/$id"
    chown root:sudo "$wrappers/$id"
    chmod 750 "$wrappers/$id"
    entry "dumoos-admin-$id.desktop" "$name" "$icon" "$wrappers/$id" \
        X-DumoOS-AdminTools "TryExec=$wrappers/$id"
    [ "$program" = - ] || restrict "$program"
done < "$source/admin.list"
restrict /usr/bin/timeshift # the command line twin of timeshift-gtk

entry dumoos-control-panel.desktop "Control Panel" preferences-system \
    "dolphin --new-window applications:/Control%%20Panel/" System
