#!/bin/sh
st="$1"
rmmod panfrost 2>/dev/null
echo power_off > /proc/gpufreqv2/mfgsys_power_control 2>/dev/null
echo power_on > /proc/gpufreqv2/mfgsys_power_control
insmod /root/panfrost.ko stop_stage="$st"
echo "insmod_rc=$?"
sleep 1
dmesg | grep -E "PFDBG|panfrost|mali" | tail -14
