#!/usr/bin/env bash
# Fixes to the installer, run while the ISO is built. Usage: installer-fixes.sh [DIR]
set -euo pipefail
calamares=${1:-/etc/calamares}
fail() { echo "installer-fixes: $*" >&2; exit 1; }

# Passwords. Ubuntu patches Calamares so that every rule is only a warning
# unless this is on, and an account with no password could be installed.
# allowWeakPasswords stays false, so there is no box to switch the rules off.
users=$calamares/modules/users.conf
sed -i 's/^allowWeakPasswordsDefault:.*/allowWeakPasswordsDefault: true/' "$users"
grep -q '^allowWeakPasswordsDefault: true' "$users" || fail "password rules are not enforced"
grep -q '^allowWeakPasswords: false' "$users" || fail "weak passwords are allowed"

# Last step. The installer gives "unmount" 10 seconds, and unmounting also has
# to clear everything cached from the new system. After copying 385,000 files a
# slow computer needs longer, and a finished install was reported as failed.
# So save and clear the cache beforehand, in a step with time to spare.
printf -- "---\ndontChroot: true\ntimeout: 3600\nscript:\n    - 'sync; echo 3 > /proc/sys/vm/drop_caches'\n" \
    > "$calamares/modules/shellprocess_dumoos_flush.conf"
settings=$calamares/settings.conf
if ! grep -q 'shellprocess@dumoos-flush' "$settings"; then
    sed -i -e 's/^instances:$/instances:\n- id: dumoos-flush\n  module: shellprocess\n  config: shellprocess_dumoos_flush.conf/' \
           -e 's/^\( *\)- umount$/\1- shellprocess@dumoos-flush\n\1- umount/' "$settings"
fi
grep -q '^- id: dumoos-flush$' "$settings" || fail "could not add the flush step"
after=$(grep -A1 'shellprocess@dumoos-flush' "$settings")
grep -q -- '- umount$' <<<"$after" \
    || fail "the flush step is not just before unmounting"
