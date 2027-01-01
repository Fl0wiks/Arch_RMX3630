#!/usr/bin/env bash
set -euo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools"
root="$tools/busybox-static-root"
mkdir -p "$tools"

if [ ! -x "$tools/apk.static" ]; then
    curl --fail --location --retry 3 --max-time 120 \
        --output "$tools/apk.static" \
        "https://gitlab.alpinelinux.org/api/v4/projects/5/packages/generic/v2.14.6/x86_64/apk.static"
    chmod 0755 "$tools/apk.static"
fi

if [ ! -x "$root/bin/busybox.static" ]; then
    rm -rf "$root"
    mkdir -p "$root"
    "$tools/apk.static" \
        --root "$root" \
        --initdb \
        --arch aarch64 \
        --repository https://dl-cdn.alpinelinux.org/alpine/v3.22/main \
        --allow-untrusted \
        --no-scripts \
        add busybox-static
fi

ls -la "$root/bin/busybox.static"
file "$root/bin/busybox.static"
"$root/bin/busybox.static" --help 2>&1 | head -2 || true
