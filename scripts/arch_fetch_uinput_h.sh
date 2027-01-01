#!/usr/bin/env bash
curl -sL -m 30 https://raw.githubusercontent.com/torvalds/linux/v5.10/include/uapi/linux/uinput.h | grep -n -A 12 "struct uinput_user_dev"
