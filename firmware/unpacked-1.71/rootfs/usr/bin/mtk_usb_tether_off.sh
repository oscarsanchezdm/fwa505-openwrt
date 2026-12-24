#!/bin/sh

# Subtract rndi0 from LAN section
lan_ifnames=$(uci get network.lan.ifname)
uci set network.lan.ifname="${lan_ifnames// rndis0/ }"
uci commit
sbin/wifi down
ifdown lan
ifup lan
sbin/wifi up
echo -e "\nConfigure usb tethering off done\n"
uci show network.lan