#!/usr/bin/env bash
set -uo pipefail
B="$HOME/rmx3630-build"
WT="$B/kernel-209"
if [ -d "$WT" ]; then
  git -C "$B/kernel" worktree remove --force "$WT" || rm -rf "$WT"
fi
git -C "$B/kernel" worktree prune
git -C "$B/kernel" worktree add "$WT" 01f8dc938ab93110bac0e72b2d235f279b4de614 || exit 1
cd "$WT"
LOG="$B/stable-patches/apply.log"
: > "$LOG"
for i in 198 199 200 201 202 203 204 205 206 207 208; do
  j=$((i + 1))
  f="$B/stable-patches/patch-5.10.${i}-${j}.xz"
  echo "=== applying $f ===" | tee -a "$LOG"
  xz -dc "$f" | patch -p1 --forward --no-backup-if-mismatch >> "$LOG" 2>&1 || echo "PATCH FAILED $i-$j" | tee -a "$LOG"
done
echo "=== rejects ==="
find . -name '*.rej' | sort
echo "=== failures in log ==="
grep -nE "FAILED|Reversed|ignored|Hunk" "$LOG" | head -60
echo "=== Makefile version ==="
head -5 Makefile
