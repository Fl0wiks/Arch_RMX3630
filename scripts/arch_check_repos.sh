#!/usr/bin/env bash
set -uo pipefail
for u in \
  "http://mi.us.mirror.archlinuxarm.org/aarch64/alarm/alarm.db" \
  "http://mi.us.mirror.archlinuxarm.org/aarch64/aur/aur.db" \
  "http://ca.us.mirror.archlinuxarm.org/aarch64/alarm/alarm.db" \
  "http://ca.us.mirror.archlinuxarm.org/aarch64/aur/aur.db" \
  "http://mi.us.mirror.archlinuxarm.org/aarch64/extra/extra.db"; do
  printf '%s -> ' "$u"
  curl -sS -L --max-time 25 -o /dev/null -w '%{http_code} %{size_download}\n' "$u" || echo ERR
done
