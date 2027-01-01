#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
echo "=== direct qemu ==="
"$QEMU" "$R/usr/bin/uname" -a; echo "exit=$?"
echo "=== proot no qemu ==="
"$PROOT" -0 -r "$R" /usr/bin/uname -a; echo "exit=$?"
echo "=== proot with qemu, verbose ==="
PROOT_NO_SECCOMP=1 "$PROOT" -v 1 -0 -r "$R" -q "$QEMU" /usr/bin/uname -a 2>&1 | tail -30; echo "exit=${PIPESTATUS[0]}"
