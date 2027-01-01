#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
for i in 1 2 3; do
out=$(timeout 25 $SSH root@192.168.0.105 'g=/sys/kernel/config/usb_gadget/rmx3630
echo "" > $g/UDC; echo "unbind_rc=$? udc=[$(cat $g/UDC)]"
rm -f $g/configs/c.1/ffs.mtp $g/configs/c.1/ffs.test 2>/dev/null || true
rmdir $g/functions/ffs.mtp $g/functions/ffs.test 2>/dev/null || true
ls $g/functions/
echo == create ffs.mtp
mkdir $g/functions/ffs.mtp; echo mkdir_rc=$?
cd $g
ln -s functions/ffs.mtp configs/c.1/; echo ln_rc=$?
ls -la configs/c.1/
echo == cleanup and rebind rndis
rm -f configs/c.1/ffs.mtp
rmdir functions/ffs.mtp
printf "%s" "musb-hdrc" > $g/UDC; echo "rebind_rc=$? udc=[$(cat $g/UDC)]"
cat /sys/class/udc/musb-hdrc/state' 2>&1)
if [ -n "$out" ]; then echo "$out"; break; fi
sleep 1
done
