#!/usr/bin/env bash
cd ~/rmx3630-build/umtp-responder
grep -n "getopt\|argv\|daemon\|-c\|-d\|Usage\|usage" src/umtprd.c | head -40
sed -n '1,120p' src/umtprd.c | tail -80
echo ==== fill_if
grep -n "fill_if_descriptor\|usb_class\|usb_subclass\|usb_protocol\|usb_vendor_id\|usb_product_id\|usb_dev_version" src/usb_gadget.c | head -30
sed -n '/static void fill_if_descriptor/,/^}/p' src/usb_gadget.c | head -40
echo ==== config parse
grep -n "usb_vendor_id\|usb_product_id\|usb_class\|usb_subclass\|usb_protocol\|perceived_device_type\|default_uid" src/mtp_cfg.c | head -20
