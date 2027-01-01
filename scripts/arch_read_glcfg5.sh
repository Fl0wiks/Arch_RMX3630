#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== CFG_ACTIVE/PASSIVE"; grep -rn "CFG_ACTIVE_CHANNEL_FILE\|CFG_PASSIVE_CHANNEL_FILE" "$C" --include=*.h --include=*.c | head
echo "=== oplus_rlm 380-460"; sed -n '380,460p' "$C/mgmt/oplus_rlm_domain.c"
echo "=== callers of oplus domain init"; grep -rn "parse_domain_cfg_file\|oplus_rlm_domain\|domain_cfg" "$C/mgmt/oplus_rlm_domain.c" | head -20
echo "=== glLoadNvram 1618-1700"; sed -n '1618,1700p' "$C/os/linux/gl_init.c"
echo "=== BufferBin callers"; grep -rn "wlanDownloadBufferBin\|wlanConnacDownloadBufferBin\|fgIsSupportPowerOnSendBufferModeCMD" "$C" --include=*.c --include=*.h | head -20
