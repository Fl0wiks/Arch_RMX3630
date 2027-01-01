#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 20 $SSH root@172.16.42.1 'g=/sys/kernel/config/usb_gadget/rmx3630
echo "UDC=$(cat $g/UDC)"
ls -la $g/functions/ $g/configs/c.1/
cd $g
echo "== try1 relative functions/ffs.mtp"
ln -s functions/ffs.mtp configs/c.1/ffs.mtp 2>&1; echo rc=$?
echo "== try2 absolute"
ln -s $g/functions/ffs.mtp configs/c.1/ffs.mtp 2>&1; echo rc=$?
echo "== try3 ../../functions/ffs.mtp"
ln -s ../../functions/ffs.mtp configs/c.1/ffs.mtp 2>&1; echo rc=$?
echo "== ls configs/c.1"
ls -la $g/configs/c.1/
echo "== dmesg"
dmesg 2>/dev/null | tail -5
echo "== journal kernel configfs"
journalctl -b -k --no-pager 2>/dev/null | grep -i -E "configfs|ffs|usb_gadget" | tail -10' 2>&1 | tail -40
