#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
for i in 1 2 3; do
out=$(timeout 15 $SSH root@192.168.0.105 'g=/sys/kernel/config/usb_gadget/rmx3630; echo "udc=[$(cat $g/UDC)] state=$(cat /sys/class/udc/musb-hdrc/state 2>&1)"; ip -br addr show usb0; cat /sys/class/udc/musb-hdrc/soft_connect 2>&1; dmesg 2>/dev/null | grep -i -E "musb|usb.*gadget|gadget.*bind|udc" | tail -8' 2>&1)
if [ -n "$out" ]; then echo "$out"; break; fi
sleep 1
done
