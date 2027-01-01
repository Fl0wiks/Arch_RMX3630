#!/usr/bin/env bash
set -uo pipefail
urls=(
  "http://mi.us.mirror.archlinuxarm.org/aarch64/core/core.db"
  "http://ca.us.mirror.archlinuxarm.org/aarch64/core/core.db"
  "https://mirrors.aliyun.com/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.cloud.tencent.com/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.huaweicloud.com/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.bfsu.edu.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.nju.edu.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.sjtug.sjtu.edu.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirror.iscas.ac.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.zju.edu.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.pku.edu.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirror.lzu.edu.cn/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.ocf.berkeley.edu/archlinuxarm/aarch64/core/core.db"
  "https://mirror.csclub.uwaterloo.ca/archlinuxarm/aarch64/core/core.db"
  "https://ftp.riken.jp/Linux/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.edge.kernel.org/archlinuxarm/aarch64/core/core.db"
  "https://mirror.yandex.ru/archlinuxarm/aarch64/core/core.db"
  "https://mirrors.melbourne.co.uk/archlinuxarm/aarch64/core/core.db"
)
probe() {
  local u="$1"
  local code
  code=$(curl -sS -L --max-time 15 -o /dev/null -w '%{http_code} %{size_download}' "$u" 2>/dev/null || echo "ERR")
  echo "$code  $u"
}
export -f probe
printf '%s\n' "${urls[@]}" | xargs -P 9 -I{} bash -c 'probe "$@"' _ {}
