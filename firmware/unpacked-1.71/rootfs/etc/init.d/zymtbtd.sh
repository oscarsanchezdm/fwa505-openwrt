#!/bin/sh

FINISH_FLAG_PATH=/xnvfile/.upgraded_halt

## default interface = eth1, common for Indoor device
IFACE_DEFAULT=eth1
## alternative interface = eth0, for Outdoor produce only 1 interface
IFACE_ALTER=eth0

case "$1" in
	start)
		if [ -f "$FINISH_FLAG_PATH" ]; then
			rm $FINISH_FLAG_PATH

			# Add sync & delay here. Avoid operator power down too fast
			sync
			sleep 1

			## LED Behavior would different on different project.
			## Each project must change following script
			## Reference behavior would be:
			##  -- Success LED should be different from any kind of normal operation combination
			##     For example, only make red LED blinking would make someone consider 
			##     it is just system booting up.
			##  -- Success LED must be easy to check. Fast blinking or different color combination
			##     are both good to be chosen.
			##  -- Similar product (NR5103 series, NR7103/NR7303 series) better has same LED behavior.
			/usr/script/multibootUpgLED.sh success
			
			# system will be halt here
			while [ 1 -gt 0 ] 
			do
				echo "system upgrade success -- please reboot device" > /dev/console
				sleep 10
			done
		else
			IFACE_NAME=$IFACE_DEFAULT
		
			## Check listening interface exists
			if [ ! -d /sys/class/net/$IFACE_NAME ]; then
				IFACE_NAME=$IFACE_ALTER
			fi
		
			ifconfig $IFACE_NAME 10.10.10.254 multicast 
			/usr/script/zyMultiboot.sh start $IFACE_NAME > /dev/console
			ifconfig $IFACE_NAME 0.0.0.0
		fi
		exit 0
		;;
	*)
		echo 'do nothing' >/dev/console
		exit 1
		;;
esac
