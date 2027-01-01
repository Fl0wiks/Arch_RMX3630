#!/usr/bin/env bash
cd ~/rmx3630-build
curl -sL -m 30 https://raw.githubusercontent.com/torvalds/linux/v5.10/drivers/usb/gadget/configfs.c -o cfgusb_510.c
grep -n "allow_link\|config_usb_cfg_link\|usb_get_function_instance\|EINVAL" cfgusb_510.c | head -30
sed -n '/static int config_usb_cfg_link/,/^}/p' cfgusb_510.c
