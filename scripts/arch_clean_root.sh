#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'ls -la /root/ | head -40; echo ---cleaning---; rm -f /root/gpufreq_test*.ko /root/panfrost.ko /root/panfrost-clean.ko /root/boot_a.img /root/pf_test*.sh /root/pf_test*.log /root/pf_dmesg.log /root/pf_stage.sh /root/pf_full.sh /root/pf_probe*.log; sync; ls -la /root/; echo ---modules---; ls -la /lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/'
