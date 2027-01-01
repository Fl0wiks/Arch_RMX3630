#!/bin/sh
exec >/root/pf_test.log 2>&1
echo "start $(date)"
echo "power: $(cat /proc/gpufreqv2/mfgsys_power_control)"
echo power_on > /proc/gpufreqv2/mfgsys_power_control
echo "power after: $(cat /proc/gpufreqv2/mfgsys_power_control)"
sync
rm -f /root/pf_dmesg.log
(while true; do dmesg | tail -12 >> /root/pf_dmesg.log; sync; sleep 0.2; done) &
LOG=$!
echo "rmmod start"
rmmod panfrost
echo "rmmod rc=$?"
echo "modprobe start $(date)"
modprobe panfrost
echo "modprobe rc=$? $(date)"
sleep 3
dmesg | tail -100 >> /root/pf_dmesg.log
sync
kill $LOG
echo "done $(date)"
