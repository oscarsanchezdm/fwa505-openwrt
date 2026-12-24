#!/bin/sh

DEBUGFLAG=`sys atsh | grep "Boot Module Debug Flag " | awk 'BEGIN {FS=": "} {print $2}'`
MACADDR=`sys atsh | grep "First MAC Address" | awk 'BEGIN {FS=": "} {print $2}'`
DEFAULT_MAC="001349510300"
DEBUG_ON="01"


case "$1" in
	start)
		# for telnet debugging and production. Only run when debug flag = 1, or compiled with specific option.
		# echo "Current DEBUGFLAG='$DEBUGFLAG' " > /dev/console
		# echo "Current MACADDR='$MACADDR' " > /dev/console

		#if debug flag is on && current mac address is default mac, then boot on MFG Mode
		if [  "$DEBUGFLAG" = "$DEBUG_ON" -a "$MACADDR" = "$DEFAULT_MAC" ]; then
			echo "== boot on MFG Mode ==" > /dev/console
		
			#start telnetd 
			/usr/sbin/telnetd -F -l /bin/ash &

		 	#using mfg_zcfg_config to replace zcfg_config.json
			cp -afL /etc/mfg_zcfg_config.json /xdata/zcfg_config.json
		
			## enable console when debug flag on(01)
			#`sed -i '/^$/d' /etc/inittab`; `sed -i '/getty/d' /etc/inittab`; `echo "::respawn:/sbin/getty 57600 ttyS1" >> /etc/inittab`;`kill -SIGHUP 1`;
		else
			echo "== boot on Normal Mode ==" > /dev/console
			## disable console when debug flag off(00)
			#`sed -i '/^$/d' /etc/inittab`; `sed -i '/getty/d' /etc/inittab`; `echo "#::respawn:/sbin/getty 57600 ttyS1" >> /etc/inittab`;`kill -SIGHUP 1`;
			rm -f /sbin/zyMultiboot
		fi	

		exit 0
		;;

	*)
		echo "unrecognized option $1, Usage: $0 {start}" > /dev/console
		exit 1
		;;

esac
