#!/bin/sh

#This script is used after sample_datacall is executed

ccmni=$1

#check ccmni
if [ "${ccmni:0:5}" != "ccmni" ] ; then
	echo "please input correct parameter"
	exit
fi

uci set network.ql_wan=interface
uci set network.ql_wan.proto=static
uci set network.ql_wan.ifname=$ccmni

# get & set ipv4 addr
ipv4_addr=$(ifconfig $ccmni | grep "inet addr" | awk '{ print $2}' | awk -F: '{print $2}')
if [ "$ipv4_addr" != '' ]; then
	echo "ipv4_addr=$ipv4_addr"
	uci set network.ql_wan.ipaddr=$ipv4_addr

	# get & set ipv4 netmask
	ipv4_mask=$(ifconfig $ccmni | grep "inet addr" | awk '{ print $3}' | awk -F: '{print $2}')
	echo "ipv4_mask=$ipv4_mask"
	uci set network.ql_wan.netmask=$ipv4_mask

	# get & set ipv4 gateway
	ipv4_gw=$(route | grep "default" | grep "$ccmni" | awk '{ print $2}')
	echo "ipv4_gw=$ipv4_gw"
	uci set network.ql_wan.gateway=$ipv4_gw
fi

# get & set ipv6 addr
ipv6_addr=$(ifconfig $ccmni | grep "Global" | awk '{ print $3}' | awk -F/ '{print $1}')
if [ "$ipv6_addr" != '' ]; then
	echo "ipv6_addr=$ipv6_addr"
	uci set network.ql_wan.ip6addr="${ipv6_addr}/128"

	# get & set ipv6 prefix
	ipv6_prefix1=$(echo "$ipv6_addr" | awk -F: '{print $1}')
	ipv6_prefix2=$(echo "$ipv6_addr" | awk -F: '{print $2}')
	ipv6_prefix3=$(echo "$ipv6_addr" | awk -F: '{print $3}')
	ipv6_prefix4=$(echo "$ipv6_addr" | awk -F: '{print $4}')
	ipv6_prefix="$ipv6_prefix1:$ipv6_prefix2:$ipv6_prefix3:$ipv6_prefix4::/64"
	echo "ipv6_prefix=$ipv6_prefix"
	uci set network.ql_wan.ip6prefix=$ipv6_prefix

	# set ipv6 gateway
	ipv6_gw=fe80::1
	echo "ipv6_gw=$ipv6_gw"
	uci set network.ql_wan.ip6gw=$ipv6_gw
fi

# delete DNS
uci del network.ql_wan.dns

#set DNS
if [ -n "$2" ]; then
	echo "$2"
	uci add_list network.ql_wan.dns=$2
fi

if [ -n "$3" ]; then
	echo "$3"
	uci add_list network.ql_wan.dns=$3
fi

if [ -n "$4" ]; then
	echo "$4"
	uci add_list network.ql_wan.dns=$4
fi

if [ -n "$5" ]; then
	echo "$5"
	uci add_list network.ql_wan.dns=$5
fi

uci commit network

ubus call network reload

lan_ifnames=$(uci get network.lan.ifname)
msg=$(ifconfig)
result=$(echo $msg | grep "rndis0")

# setup rndis
if [[ "$result" != '' ]]; then
	echo "find rndis0"
else
	echo "not find rndis0"
	uci set network.lan.ifname="$lan_ifnames rndis0"
	uci commit
	ifdown lan
	ifup lan
	echo -e "\nConfigure usb tethering on done\n"
	uci show network.lan
fi

# set firewall
uci set firewall.@defaults[0].forward=ACCEPT
uci commit firewall
/etc/init.d/firewall reload

