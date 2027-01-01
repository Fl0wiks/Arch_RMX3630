#!/usr/bin/env bash
set -euo pipefail

base="$HOME/rmx3630-arch"
tools="$base/tools"
debs="$tools/debs"
root="$tools/root"

mkdir -p "$debs" "$root"

cd "$debs"
for pkg in erofs-utils libdeflate0 zstd proot libtalloc2 qemu-user fakeroot; do
    if ! ls "${pkg}"_*.deb >/dev/null 2>&1; then
        apt-get download "$pkg"
    fi
done

for deb in *.deb; do
    dpkg-deb -x "$deb" "$root"
done

export LD_LIBRARY_PATH="$root/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
echo "--- versions ---"
"$root/usr/bin/fsck.erofs" --version 2>&1 | head -1 || true
"$root/usr/bin/zstd" --version 2>&1 | head -1 || true
"$root/usr/bin/proot" --version 2>&1 | head -1 || true
"$root/usr/bin/qemu-aarch64" --version 2>&1 | head -1 || true
echo "--- done ---"
