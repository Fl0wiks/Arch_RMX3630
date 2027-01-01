#!/usr/bin/env bash
cd ~/rmx3630-build/umtp-responder
grep -n "show_hidden\|hidden" src/mtp_cfg.c inc/*.h | head -20
