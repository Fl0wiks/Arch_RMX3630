#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'sha256sum /lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko; strings /lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko | grep PFDBG | head -30; echo ---; ls -la /lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/; echo ---; modinfo /lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko | head -20'
