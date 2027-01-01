#!/bin/sh
rmmod panfrost 2>/dev/null
echo power_off > /proc/gpufreqv2/mfgsys_power_control 2>/dev/null
echo power_on > /proc/gpufreqv2/mfgsys_power_control
insmod /root/panfrost.ko
echo "insmod_rc=$?"
sleep 2
dmesg | grep -E "PFDBG|panfrost|drm" | tail -30
echo "---drm---"
ls -la /sys/class/drm/ 2>&1
echo "---render---"
cat /sys/class/drm/renderD128/dev 2>&1
echo "---lsmod---"
lsmod | grep -E "panfrost|gpu_sched"
echo "---driver---"
ls -l /sys/bus/platform/devices/13000000.mali/driver 2>&1
