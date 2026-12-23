#!/usr/bin/env bash
# Security hardening. Runs on every install; there is no option to turn it off.
set -euo pipefail
repo=$1
. "$repo/scripts/lib.sh"
source=$repo/config/security

# Firewall: refuse all incoming connections, allow outgoing.
sed -i -e 's/^DEFAULT_INPUT_POLICY=.*/DEFAULT_INPUT_POLICY="DROP"/' \
       -e 's/^DEFAULT_FORWARD_POLICY=.*/DEFAULT_FORWARD_POLICY="DROP"/' \
       -e 's/^DEFAULT_OUTPUT_POLICY=.*/DEFAULT_OUTPUT_POLICY="ACCEPT"/' /etc/default/ufw
sed -i 's/^ENABLED=.*/ENABLED=yes/' /etc/ufw/ufw.conf
systemctl enable ufw apparmor

# Automatic security updates, for Ubuntu packages and Flatpak apps.
install -m 644 "$source/20auto-upgrades" /etc/apt/apt.conf.d/20auto-upgrades
install -m 644 "$repo/config/systemd/dumoos-flatpak-update.service" \
               "$repo/config/systemd/dumoos-flatpak-update.timer" /etc/systemd/system/
systemctl enable dumoos-flatpak-update.timer

install -m 644 "$source/sysctl.conf" /etc/sysctl.d/90-dumoos.conf

# A broken sudoers file locks you out of sudo, so check it first.
visudo -cf "$source/sudoers" >/dev/null || die "sudoers rules rejected"
install -m 440 "$source/sudoers" /etc/sudoers.d/90-dumoos

install -d /etc/security/pwquality.conf.d
install -m 644 "$source/pwquality.conf" /etc/security/pwquality.conf.d/dumoos.conf

# Lock the screen when idle and after sleep.
install -m 644 "$source/kscreenlockerrc" /etc/xdg/kscreenlockerrc

# The live USB session has no password, so the lock screen is removed there
# (in memory only; installed systems keep it).
install -m 644 "$repo/config/systemd/dumoos-live.service" /etc/systemd/system/
systemctl enable dumoos-live.service

# Always ask for a password at sign-in.
install -d /etc/sddm.conf.d
printf '[Autologin]\nUser=\nSession=\n' > /etc/sddm.conf.d/zz-dumoos.conf
if [ -f /etc/sddm.conf ]; then
    sed -i '/^\[Autologin\]/,/^\[/ s/^User=.*/User=/' /etc/sddm.conf
fi

# Users cannot read each other's files.
sed -i 's/^HOME_MODE.*/HOME_MODE\t0700/' /etc/login.defs
sed -i 's/^#\?DIR_MODE=.*/DIR_MODE=0700/' /etc/adduser.conf
while IFS=: read -r _ _ uid _ _ home _; do
    if [ "$uid" -ge 1000 ] && [ "$uid" -lt 60000 ] && [ -d "$home" ]; then
        chmod 700 "$home"
    fi
done < /etc/passwd

if ! is_image_build; then
    ufw --force enable
    sysctl --quiet --system
fi
