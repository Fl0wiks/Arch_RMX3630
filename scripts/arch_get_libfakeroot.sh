#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
echo "=== existing fakeroot files ==="
find "$tools" -name '*fakeroot*' -o -name 'faked*' | sort
echo "=== tools dirs ==="
ls "$tools/usr/bin" | head -30
ls "$tools/usr/lib/x86_64-linux-gnu" | head -30
echo "=== download libfakeroot ==="
cd "$base/tools"
mkdir -p debs
cd debs
apt-get download libfakeroot 2>&1 | tail -3
ls -la *.deb | tail -5
for d in libfakeroot*.deb; do
    [ -f "$d" ] && dpkg-deb -x "$d" "$tools"
done
echo "=== after extract ==="
find "$tools" -name 'libfakeroot*' | sort
