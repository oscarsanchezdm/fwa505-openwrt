#!/bin/sh
### echo "POST start"

# Delay X seconds execution, in order to wait all module finish initialization.  
sleep 35

echo "=== POST self-boot-up check ===" > /dev/console

postfailure=""

# LTe/5G Module
wan_ret=`ls /dev/ttyCMIPC6 | grep /dev/ttyCMIPC6`
if [ ! -z "$wan_ret" ]; then
	echo "WAN(tty)              : OK" > /dev/console
else
	echo "WAN(tty)              : FAILED" > /dev/console
	postfailure="YES"
fi	

# 2.4G WiFi  (PCI-A)
interfaceret=`ls /proc/bus/pci/ | grep "0000:01"`
if [ ! -z "$interfaceret" ]; then
	echo "WIFI 2.4G             : OK" > /dev/console
else
	postfailure="YES"
	echo "WIFI 2.4G             : FAILED" > /dev/console
fi

## Double check if ra0 driver initialization failure
interfaceret=`/sbin/ifconfig ra0 | grep "Link encap:Ethernet"`
if [ ! -z "$interfaceret" ]; then
	echo "RA0                   : OK" > /dev/console
else
	postfailure="YES"
	echo "RA0                   : FAILED" > /dev/console
fi

sleep 1

# 5G WiFi  (PCI-A)
interfaceret=`ls /proc/bus/pci/ | grep "0000:01"`
if [ ! -z "$interfaceret" ]; then
	echo "WIFI 5G               : OK" > /dev/console
else
	postfailure="YES"
	echo "WIFI 5G               : FAILED" > /dev/console
fi

## Double check if rai0 driver initialization failure
interfaceret=`/sbin/ifconfig rai0 | grep "Link encap:Ethernet"`
if [ ! -z "$interfaceret" ]; then
	echo "RAI0                  : OK" > /dev/console
else
	postfailure="YES"
	echo "RAI0                  : FAILED" > /dev/console
fi

interfaceret=`/sbin/ifconfig eth0 | grep "Link encap:Ethernet"`
if [ ! -z "$interfaceret" ]; then
	echo "ETH0                  : OK" > /dev/console
else
	postfailure="YES"
	echo "ETH0                  : FAILED" > /dev/console
fi

interfaceret=`/usr/bin/switch phy cl22 r 0 0 | grep "1040"`
if [ ! -z "$interfaceret" ]; then
	echo "ETH PHY0              : OK" > /dev/console
else
	postfailure="YES"
	echo "ETH PHY0              : FAILED" > /dev/console
fi

interfaceret=`/usr/bin/switch phy cl22 r 1 0 | grep "1040"`
if [ ! -z "$interfaceret" ]; then
	echo "ETH PHY1              : OK" > /dev/console
else
	postfailure="YES"
	echo "ETH PHY1              : FAILED" > /dev/console
fi

interfaceret=`/sbin/ifconfig br0 | grep "Link encap:Ethernet"`
if [ ! -z "$interfaceret" ]; then
	echo "BR0                   : OK" > /dev/console
else
	postfailure="YES"
	echo "BR0                   : FAILED" > /dev/console
fi

if [ ! -z "$postfailure" ]; then
	echo "<<< Device failed during initializing >>>" > /dev/console
	zyledctl SYS_R on
else
	echo "<<< ======================= >>>" > /dev/console
	echo "<<< Device is ready for use >>>" > /dev/console
	echo "<<< ======================= >>>" > /dev/console
	zyledctl SYS_G on
fi
