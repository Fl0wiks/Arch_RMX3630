#!/usr/bin/env bash
set -euo pipefail
R="$HOME/rmx3630-arch/rootfs"
G="$R/etc/pacman.d/gnupg"
rm -rf "$G"
mkdir -p "$G"
chmod 755 "$G"
export GNUPGHOME="$G"
cat > "$G/gpg.conf" <<'EOF'
no-greeting
no-permission-warning
keyserver-options timeout=10
keyserver-options import-clean
keyserver-options no-self-sigs-only
EOF
cat > "$G/gpg-agent.conf" <<'EOF'
disable-scdaemon
EOF
gpg --batch --gen-key <<'EOF'
Key-Type: RSA
Key-Length: 4096
Key-Usage: sign
Name-Real: Pacman Keyring Master Key
Name-Email: pacman@localhost
Expire-Date: 0
%no-protection
%commit
EOF
gpg --quiet --import "$R/usr/share/pacman/keyrings/archlinuxarm.gpg"
gpg --quiet --import "$R/usr/share/pacman/keyrings/archlinux.gpg"
for f in "$R/usr/share/pacman/keyrings/"*-trusted; do
    while IFS=: read -r key_id _; do
        [[ -z "$key_id" || "$key_id" == \#* ]] && continue
        gpg --batch --yes --lsign-key "$key_id" >/dev/null 2>&1 || echo "lsign failed: $key_id"
    done < "$f"
    gpg --batch --import-ownertrust "$f" >/dev/null 2>&1 || true
done
for f in "$R/usr/share/pacman/keyrings/"*-revoked; do
    [ -s "$f" ] || continue
    while read -r key_id; do
        [ -z "$key_id" ] && continue
        printf 'disable\nquit\n' | gpg --command-fd 0 --no-auto-check-trustdb --quiet --batch --edit-key "$key_id" >/dev/null 2>&1 || true
    done < "$f"
done
gpg --batch --update-trustdb >/dev/null 2>&1 || true
gpg --list-keys 2>/dev/null | grep -c '^pub'
gpg --list-keys 2>/dev/null | grep '^uid' | head -10
ls -la "$G" | head -15
