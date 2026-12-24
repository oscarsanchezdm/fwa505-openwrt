#!/bin/sh

#This script is used after sample_datacall is executed

ccmni=$1
dev=$2

# check ccmni
if [ "${ccmni:0:5}" != "ccmni" ] ; then
	echo "please input correct parameter"
	exit
fi

# check dev
if [ "${dev:0:3}" != "eth" ] && [ "${dev:0:3}" != "ra0" ] && [ "${dev:0:4}" != "rai0" ]; then
	echo "please input correct parameter"
	exit
fi

# reset bridge
ql_reset_bridge.sh

# enable bridge_mode contrl
echo 1 > /proc/ccmni/bridge_mode_control


if [ "${dev:0:3}" != "ra0" ] && [ "${dev:0:4}" != "rai0" ]; then
	uci_ifname="$dev $ccmni"
else
	uci_ifname="$ccmni"
fi
uci set network.lan.ifname="$uci_ifname"

macaddr=$(cat /sys/class/net/$ccmni/address)
uci set network.lan.macaddr="$macaddr"

# get ipv4
ipv4_addr=$(ifconfig $ccmni | grep "inet addr" | awk '{ print $2}' | awk -F: '{print $2}')
if [ "$ipv4_addr" != '' ]; then
	# get & set ipv4 netmask
	str=$(ifconfig $ccmni | grep "inet addr")
	begin=$(ifconfig $ccmni | grep "inet addr" | awk -v param="Mask" '{print(match( $0, param ))}')
	ipv4_mask=${str:$(( $begin + 4))}
	echo "ipv4_mask=$ipv4_mask"
	uci set network.lan.netmask=$ipv4_mask

	# get & set ipv4 gateway
	ipv4_gw=$(route | grep "default" | grep "$ccmni" | awk '{ print $2}')
	echo "ipv4_gw=$ipv4_gw"
	uci set network.lan.gateway=$ipv4_gw

	dhcp_offset=$(echo "$ipv4_addr" | awk -F. '{print $4}')

	base_offset=8
	while [ $base_offset -le 256 ]
	do
		tmp=$(( $dhcp_offset % $base_offset ))
		if [ $tmp -eq 0 ] || [ $tmp -eq $(( $base_offset - 1 )) ] ; then
			base_offset=$(( $base_offset * 2 ))
			let base_offset*=2
			continue
		fi

		if [ $(( $tmp + 2 )) -lt $base_offset ] ; then
			lan_addr3=$(($dhcp_offset+2))
		else
			lan_addr3=$(($dhcp_offset-2))
		fi
		break
	done

	lan_addr0=$(echo "$ipv4_addr" | awk -F. '{print $1}')
	lan_addr1=$(echo "$ipv4_addr" | awk -F. '{print $2}')
	lan_addr2=$(echo "$ipv4_addr" | awk -F. '{print $3}')
	lan_addr="$lan_addr0.$lan_addr1.$lan_addr2.$lan_addr3"
	uci set network.lan.ipaddr="$lan_addr"

	# set dhcp
	uci set dhcp.lan.start="$dhcp_offset"
	uci set dhcp.lan.limit=1
	uci add_list dhcp.lan.dhcp_option="1,$ipv4_mask"
	uci add_list dhcp.lan.dhcp_option="3,$ipv4_gw"
else
	uci set network.lan.ipaddr="192.168.1.1"
	uci set network.lan.netmask="255.255.255.0"
	uci set dhcp.lan.start=150
	uci set dhcp.lan.limit=100
fi

# get ipv6
ipv6_addr=$(ifconfig $ccmni | grep "Scope:Link" | awk '{ print $3}' | awk -F/ '{print $1}')
if [ "$ipv6_addr" != '' ]; then
	echo "ipv6_addr=$ipv6_addr"
	sysctl -w net.ipv6.conf.default.router_solicitations=3
	sysctl -w net.ipv6.conf.default.accept_ra=2
	uci set network.lan.ip6addr="$ipv6_addr"
fi


#set DNS
if [ -n "$3" ]; then
	echo "$3"
	len=$(echo "$3" | awk '{print length($0)}')
	if [ $len -gt 0 ] && [ $len -lt 16 ] ; then
		uci add_list dhcp.lan.dhcp_option="6,$3"
	elif [ $len -gt 16 ] && [ $len -lt 46 ] ; then
		uci add_list dhcp.lan.dns="$3"
	fi
fi

if [ -n "$4" ]; then
	echo "$4"
	len=$(echo "$4" | awk '{print length($0)}')
	if [ $len -gt 0 ] && [ $len -lt 16 ] ; then
		uci add_list dhcp.lan.dhcp_option="6,$4"
	elif [ $len -gt 16 ] && [ $len -lt 46 ] ; then
		uci add_list dhcp.lan.dns="$4"
	fi
fi

if [ -n "$5" ]; then
	echo "$5"
	len=$(echo "$5" | awk '{print length($0)}')
	if [ $len -gt 0 ] && [ $len -lt 16 ] ; then
		uci add_list dhcp.lan.dhcp_option="6,$5"
	elif [ $len -gt 16 ] && [ $len -lt 46 ] ; then
		uci add_list dhcp.lan.dns="$5"
	fi
fi

if [ -n "$6" ]; then
	echo "$6"
	len=$(echo "$6" | awk '{print length($0)}')
	if [ $len -gt 0 ] && [ $len -lt 16 ] ; then
		uci add_list dhcp.lan.dhcp_option="6,$6"
	elif [ $len -gt 16 ] && [ $len -lt 46 ] ; then
		uci add_list dhcp.lan.dns="$6"
	fi
fi


uci commit
ip addr flush dev $ccmni
ifup lan

/etc/init.d/dnsmasq restart

brctl addif br-lan $ccmni
brctl addif br-lan $dev
