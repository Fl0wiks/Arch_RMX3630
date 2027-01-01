#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'ls -la /root/pf_test3.log /root/pf_dmesg.log 2>&1; echo ---testlog---; cat /root/pf_test3.log; echo ---dmesglog-lines---; wc -l /root/pf_dmesg.log; echo ---dmesglog-head---; head -20 /root/pf_dmesg.log; echo ---dmesglog-tail---; tail -20 /root/pf_dmesg.log; echo ---uptime---; uptime; echo ---dmesg-now---; dmesg | tail -30'
