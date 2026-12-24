#!/bin/sh
#
# The setting is for NR5103EV2 (mt7531), use port1 as LAN/WAN
# only port6 connect to sgmii@0, port5 NC
#
# for LTE indoor CPE (mt7621/mt7530), use first port as LAN/WAN interface.
#  
set_vlan_map()
{
	# vlan priority tag => skb->priority mapping
	vconfig set_ingress_map $1 0 0
	vconfig set_ingress_map $1 1 1
	vconfig set_ingress_map $1 2 2
	vconfig set_ingress_map $1 3 3
	vconfig set_ingress_map $1 4 4
	vconfig set_ingress_map $1 5 5
	vconfig set_ingress_map $1 6 6
	vconfig set_ingress_map $1 7 7

	# skb->priority => vlan priority tag mapping
	vconfig set_egress_map $1 0 0
	vconfig set_egress_map $1 1 1
	vconfig set_egress_map $1 2 2
	vconfig set_egress_map $1 3 3
	vconfig set_egress_map $1 4 4
	vconfig set_egress_map $1 5 5
	vconfig set_egress_map $1 6 6
	vconfig set_egress_map $1 7 7
}

configVIF()
{
	echo "##### configVIF #####"
#		ifconfig eth0 up
		vconfig add eth0 1
#		set_vlan_map eth0.1
#		sleep 1
		vconfig add eth0 2
#		set_vlan_map eth0.2
		ifconfig eth0 up
#		sleep 1
#		ifconfig eth2.1 up
#		ifconfig eth2.2 up
}

resetVIF()
{
	echo "##### resetVIF #####"	
		ifconfig eth0.1 down
		ifconfig eth0.2 down
		vconfig rem eth0.1
		vconfig rem eth0.2
		ifconfig eth0 down
		sleep 1
		ifconfig eth0 up
}
# NR5103Ev2 use port1 as WAN port
# protmap is actual LWLLL
configWLLLL()
{
	echo '##### config Switch vlan partition (WLLLL) #####'
	#LAN/WAN ports as security mode
		switch reg w 2004 ff0003 #port0
		switch reg w 2104 ff0003 #port1
		switch reg w 2204 ff0003 #port2
		switch reg w 2304 ff0003 #port3
		switch reg w 2404 ff0003 #port4
#		switch reg w 2504 ff0003 #port5
	#LAN/WAN ports as transparent port
		switch reg w 2010 810000c0 #port0
		switch reg w 2110 810000c0 #port1
		switch reg w 2210 810000c0 #port2
		switch reg w 2310 810000c0 #port3	
		switch reg w 2410 810000c0 #port4
#		switch reg w 2510 810000c0 #port5
	#set CPU/P5 port as user port
#		switch reg w 2510 81000000 #port5
#		switch reg w 2610 81000000 #port6
	#set CPU/P7 port as user port
#		switch reg w 2610 81000000 #port6
#		switch reg w 2710 81000000 #port7
	#Tag in VLAN trunk
		switch reg w 2504 20ff0003 #port5, Egress VLAN Tag Attribution=tagged
		switch reg w 2604 20ff0003 #port6, Egress VLAN Tag Attribution=tagged
#		switch reg w 2704 20ff0003 #port7, Egress VLAN Tag Attribution=tagged
	echo "Special Tag Disabled"
		switch reg w 2510 81000000 #port5
		switch reg w 2610 81000000 #port6
	#set PVID
		switch reg w 2014 10001 #port0
		switch reg w 2114 10002 #port1
		switch reg w 2214 10001 #port2
		switch reg w 2314 10001 #port3
		switch reg w 2414 10001 #port4
#		switch reg w 2514 10001 #port5
	#VLAN member port
		switch vlan set 0 1 10111010
		switch vlan set 1 2 01000010
#		switch vlan set 1 2 10000011
#	SGMII SSC enable port6, to depress interference to wifi
		switch reg w 6110 40000000
		switch reg w 6100 120044f
	#clear mac table if vlan configuration changed
		switch clear
}

configLLLLW()
{
	echo '##### config Switch vlan partition (LLLLW) #####'
	#LAN/WAN ports as security mode
		switch reg w 2004 ff0003 #port0
		switch reg w 2104 ff0003 #port1
		switch reg w 2204 ff0003 #port2
		switch reg w 2304 ff0003 #port3
		switch reg w 2404 ff0003 #port4
#		switch reg w 2504 ff0003 #port5
	#LAN/WAN ports as transparent port
		switch reg w 2010 810000c0 #port0
		switch reg w 2110 810000c0 #port1
		switch reg w 2210 810000c0 #port2
		switch reg w 2310 810000c0 #port3	
		switch reg w 2410 810000c0 #port4
#		switch reg w 2510 810000c0 #port5
	#set CPU/P7 port as user port
#		switch reg w 2510 81000000 #port5
#		switch reg w 2610 81000000 #port6
#		switch reg w 2710 81000000 #port7
	#Tag in VLAN trunk
		switch reg w 2504 20ff0003 #port5, Egress VLAN Tag Attribution=tagged
		switch reg w 2604 20ff0003 #port6, Egress VLAN Tag Attribution=tagged
#		switch reg w 2704 20ff0003 #port7, Egress VLAN Tag Attribution=tagged
	echo "Special Tag Disabled"
		switch reg w 2510 81000000 #port5
		switch reg w 2610 81000000 #port6
	#set PVID
		switch reg w 2014 10001 #port0
		switch reg w 2114 10001 #port1
		switch reg w 2214 10001 #port2
		switch reg w 2314 10001 #port3
		switch reg w 2414 10002 #port4
#		switch reg w 2514 10001 #port5
	#VLAN member port
		switch vlan set 0 1 11110010
		switch vlan set 1 2 00001010
#	SGMII SSC enable port6, to depress interference to wifi
		switch reg w 6110 40000000
		switch reg w 6100 120044f
	#clear mac table if vlan configuration changed
		switch clear
}

case "$1" in
	start)
		echo "start - init VLAN interface and switch..."
		configVIF
		configLLLLW
#		configWLLLL
                exit 0
                ;;

        reload)
                echo "reload - disable then enable Lan..."
		resetVIF
		configVIF
		configLLLLW
                exit 0
                ;;

        stop)
                echo "stop - stop Lan and Wan , All ethernet interface will be disconnected..."
#               sleep 10
                ifconfig eth0 down
                exit 0
                ;;
        lan)
                echo "lan - set first port as lan interface..."
		configLLLLW
                exit 0
                ;;

        wan)
                echo "wan - set first port as wan interface..."
		configWLLLL
                exit 0
                ;;

        *)
                echo "$0: unrecognized option $1"
		echo "Usage:"
		echo "  $0 start - init VLAN interface and switch..."
		echo "  $0 reload - disable then enable Lan..."
		echo "  $0 stop - stop Lan and Wan , All ethernet interface will be disconnected..."
		echo "  $0 lan - set first port as lan interface..."
		echo "  $0 wan - set first port as wan interface..."
                exit 1
                ;;

esac
