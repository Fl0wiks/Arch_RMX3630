#!/usr/bin/env bash
set -uo pipefail
cd ~/rmx3630-build/umtp-responder
aarch64-linux-gnu-gcc --version | head -1
make clean >/dev/null 2>&1 || true
make CC=aarch64-linux-gnu-gcc SYSTEMD=0 2>&1 | tail -30
echo "rc=$?"
ls -la umtprd 2>&1
file umtprd 2>&1
aarch64-linux-gnu-readelf -d umtprd 2>/dev/null | grep -E "NEEDED|RPATH" | head
