#!/usr/bin/env bash
set -uo pipefail
urls=(
  "http://mi.us.mirror.archlinuxarm.org/aarch64/core/core.db"
  "http://ca.us.mirror.archlinuxarm.org/aarch64/core/core.db"
  "http://eu.mirror.archlinuxarm.org/aarch64/core/core.db"
  "http://de.mirror.archlinuxarm.org/aarch64/core/core.db"
  "http://sg.mirror.archlinuxarm.org/aarch64/core/core.db"
  "http://jp.mirror.archlinuxarm.org/aarch64/core/core.db"
  "http://au.mirror.archlinuxarm.org/aarch64/core/core.db"
  "http://ftp.osuosl.org/pub/archlinuxarm/aarch64/core/core.db"
  "https://ftp.osuosl.org/pub/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.tuna.tsinghua.edu.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.ustc.edu.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirror.funami.tech/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.kernel.org/archlinuxarm/aarch64/core/core.db"
  "https://mirror.2degrees.nz/archlinuxarm/aarch64/core/core.db"
  "https://mirror.archlinuxarm.org/aarch64/core/core.db"
)
for u in "${urls[@]}"; do
  code=$(curl -sS -L --max-time 12 -o /dev/null -w '%{http_code} %{size_download}' "$u" 2>/dev/null || echo "ERR")
  echo "$code  $u"
done
