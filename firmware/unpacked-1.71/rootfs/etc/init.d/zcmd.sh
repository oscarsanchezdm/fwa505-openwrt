#!/bin/sh

export PATH=/home/bin:/home/scripts:/opt/bin:/bin:/sbin:/usr/bin:/usr/sbin
export LD_LIBRARY_PATH=/lib/public:/lib/private:/usr/lib:/lib:/usr/lib/ebtables:/usr/lib/iptables

case "$1" in
	start)
		mkdir -p /var/lib/.sock/
		mkdir -p /var/wwan
		chmod 777 /var/lib/.sock/
		chmod 777 /var/wwan

		taskset -p 1 $$ 

		## workaround to fix /etc/passwd duplicate root entry
		## if root account doesn't created by zcmd, post.sh should add it back for debug purpose
		cat /rom/etc/passwd | grep -v "^root:" > /etc/passwd2
		mv /etc/passwd2 /etc/passwd

		## Before zcmd start, check reset button.
		## If it is pressed, clear /xdata/ 's configuration file -- make a clean bootup
		RST=`cat /sys/class/gpio/btn\:reset/value`
		if [ "$RST" == "1" ]; then
			rm /xdata/zcfg_*
			sync
			echo "------- Reset button is pressed, clear all old config" > /dev/console
			sleep 1
		fi
	
		if [ -f /xdata/.zdbg ]; then	
			echo "------- zcmd debugging flag set, redirect output" > /dev/console
			/bin/zcmd > /dev/console
		else
			echo "------- zcmd output disabled by procd" > /dev/console
			/bin/zcmd
		fi
		
		exit 0
		;;

	*)
		echo "$0: unrecognized option $1"
		exit 1
		;;

esac

