#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== DT node properties ====="
$R 'for p in compatible reg clocks clock-names power-domains power-domain-names mali-supply sram-supply resets reset-names operating-points-v2 interrupt-names interrupts status; do f=/sys/firmware/devicetree/base/soc/mali@13000000/$p; if [ -e "$f" ]; then printf "%s: " "$p"; tr "\0" " " < "$f" | head -c 300; echo; fi; done'
echo "===== DT node listing ====="
$R 'ls /sys/firmware/devicetree/base/soc/mali@13000000/ 2>&1'
echo "===== OPP table ====="
$R 'ls /sys/firmware/devicetree/base/soc/mali@13000000/opp* 2>&1 | head; ls /sys/kernel/debug/opp 2>&1 | head'
echo "===== regulators ====="
$R 'ls /sys/class/regulator/ 2>&1 | head -20; for r in /sys/class/regulator/regulator.*; do echo "$(cat $r/name 2>/dev/null) $(cat $r/state 2>/dev/null)"; done | head -30'
echo "===== done ====="
