#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
for i in 1 2 3; do
out=$(timeout 25 $SSH root@192.168.0.105 'g=/sys/kernel/config/usb_gadget/rmx3630
udc=$(cat $g/UDC); echo "udc=$udc"
printf "" > $g/UDC
echo "unbound: [$(cat $g/UDC)]"
echo == ffs.mtp dir
ls -la $g/functions/ffs.mtp/
echo == create ffs.test
mkdir $g/functions/ffs.test 2>&1; echo mkdir_rc=$?
ls -la $g/functions/ffs.test/
cd $g
echo == link ffs.test
ln -s functions/ffs.test configs/c.1/ffs.test 2>&1; echo ln_rc=$?
ls -la configs/c.1/
echo == link ffs.mtp
ln -s functions/ffs.mtp configs/c.1/ffs.mtp 2>&1; echo ln2_rc=$?
ls -la configs/c.1/
rm -f configs/c.1/ffs.test 2>/dev/null || true
rmdir functions/ffs.test 2>/dev/null || true
printf "%s" "$udc" > $g/UDC
echo "rebound: [$(cat $g/UDC)]"
cat /sys/class/udc/musb-hdrc/state' 2>&1)
if [ -n "$out" ]; then echo "$out"; break; fi
sleep 1
done
