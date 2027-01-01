#!/usr/bin/env bash
set -uo pipefail
mkdir -p ~/rmx3630-build
cd ~/rmx3630-build
rm -rf umtp-responder
git clone --depth 1 https://github.com/viveris/uMTP-Responder.git umtp-responder 2>&1 | tail -3
ls umtp-responder
echo ==== README head
head -120 umtp-responder/README.md 2>/dev/null
echo ==== files
ls umtp-responder/src umtp-responder/examples 2>/dev/null
