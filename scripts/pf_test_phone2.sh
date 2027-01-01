#!/bin/sh
exec >/root/pf_test2.log 2>&1
echo "start $(date)"
echo power_on > /proc/gpufreqv2/mfgsys_power_control
echo "power: $(cat /proc/gpufreqv2/mfgsys_power_control)"
sync
rmmod panfrost
echo "rmmod rc=$?"
sync
rm -f /root/pf_dmesg.log
(while true; do dmesg | tail -5 >> /root/pf_dmesg.log; sync; sleep 0.1; done) &
LOG=$!
echo "modprobe start $(date)"
sync
modprobe panfrost
echo "modprobe rc=$? $(date)"
sync
sleep 2
dmesg | tail -60 >> /root/pf_dmesg.log
sync
kill $LOG
echo "done $(date)"
