#!/usr/bin/env bash
set -euo pipefail
G="$HOME/rmx3630-arch/rootfs/etc/pacman.d/gnupg"
touch "$G/pubring.gpg" "$G/secring.gpg"
chmod 644 "$G/pubring.gpg"
chmod 600 "$G/secring.gpg"
chmod 644 "$G/trustdb.gpg" "$G/gpg.conf" "$G/gpg-agent.conf"
chmod 700 "$G"
ls -la "$G" | head -15
