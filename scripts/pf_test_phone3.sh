#!/bin/sh
exec >/root/pf_test3.log 2>&1
echo "start $(date)"
rm -f /root/pf_dmesg.log
(while true; do dmesg | tail -8 >> /root/pf_dmesg.log; sync; sleep 0.1; done) &
LOG=$!
sleep 1
echo "logger started"
echo power_on > /proc/gpufreqv2/mfgsys_power_control
echo "power: $(cat /proc/gpufreqv2/mfgsys_power_control)"
rmmod panfrost
echo "rmmod rc=$?"
sync
echo "modprobe start $(date)"
sync
modprobe panfrost
echo "modprobe rc=$? $(date)"
sync
sleep 2
dmesg | tail -100 >> /root/pf_dmesg.log
sync
kill $LOG
echo "done $(date)"
