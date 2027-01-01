#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'sha256sum /dev/sdc34; echo ---; sha256sum /mnt/a/LinuxRMX3630/dist/arch/boot_a.img /mnt/a/LinuxRMX3630/dist/arch/boot_a_flasher.img 2>&1'
