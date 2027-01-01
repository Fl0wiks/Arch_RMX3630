#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
cache="$base/rootfs/var/cache/pacman/pkg"
list="$base/work/install-urls.txt"
MIRRORS="https://mirrors.aliyun.com/archlinuxarm https://mirrors.bfsu.edu.cn/archlinuxarm https://mirror.iscas.ac.cn/archlinuxarm https://mirrors.ocf.berkeley.edu/archlinuxarm http://mi.us.mirror.archlinuxarm.org http://ca.us.mirror.archlinuxarm.org"

download_one() {
    local url="$1"
    case "$url" in file://*) return 0 ;; esac
    local file="${url##*/}"
    local sub="${url#*/aarch64/}"
    local dest="$cache/$file"
    local sigdest="$cache/$file.sig"
    local m
    if [ ! -s "$dest" ]; then
        for m in $MIRRORS; do
            if curl -sS -L --retry 2 --retry-delay 1 --connect-timeout 15 --max-time 240 \
                -C - -o "$dest" "$m/aarch64/$sub" 2>/dev/null && [ -s "$dest" ]; then
                break
            fi
            rm -f "$dest"
        done
    fi
    if [ ! -s "$dest" ]; then
        echo "FAIL $file"
        return 1
    fi
    if [ ! -s "$sigdest" ]; then
        for m in $MIRRORS; do
            if curl -sS -L --retry 2 --retry-delay 1 --connect-timeout 15 --max-time 60 \
                -o "$sigdest" "$m/aarch64/$sub.sig" 2>/dev/null && [ -s "$sigdest" ]; then
                break
            fi
            rm -f "$sigdest"
        done
    fi
    echo "OK $file"
}
export -f download_one
export cache MIRRORS

grep '^http' "$list" | sort -u > "$base/work/download-list.txt"
echo "to download: $(wc -l < "$base/work/download-list.txt")"
cat "$base/work/download-list.txt" | xargs -P 8 -I{} bash -c 'download_one "$@"' _ {}
echo "=== missing check ==="
missing=0
while read -r u; do
    f="${u##*/}"
    if [ ! -s "$cache/$f" ]; then echo "MISSING $f"; missing=$((missing+1)); fi
done < "$base/work/download-list.txt"
echo "missing=$missing"
du -sh "$cache"
