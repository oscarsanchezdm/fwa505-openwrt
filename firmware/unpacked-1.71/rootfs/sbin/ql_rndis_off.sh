#!/bin/sh

lan_ifnames=$(uci get network.lan.ifname)
msg=$(ifconfig)
result=$(echo $msg | grep "rndis0")

# teardown rndis
if [[ "$result" != '' ]]; then
	echo "find rndis0"
	uci set network.lan.ifname="${lan_ifnames// rndis0/ }"
	uci commit
	ifdown lan
	ifup lan
	echo -e "\nConfigure usb tethering off done\n"
	uci show network.lan
else
	echo "not find rndis0"
fi

# set firewall
uci set firewall.@defaults[0].forward=REJECT
uci commit firewall
/etc/init.d/firewall reload

# clear network
uci del network.ql_wan
uci commit network
