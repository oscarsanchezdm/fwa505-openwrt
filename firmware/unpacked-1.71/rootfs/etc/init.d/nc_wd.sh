#!/bin/sh

export PATH=/home/bin:/home/scripts:/opt/bin:/bin:/sbin:/usr/bin:/usr/sbin
export LD_LIBRARY_PATH=/lib/public:/lib/private:/usr/lib:/lib

case "$1" in
	start)
		# Prepare folder for debug 
		mkdir -m777 /dbg

		# Step 0. Prepare configuration and loack file path
		cp -r /etc/libnetconf /var/.
		cp -r /etc/lib/libnetconf /var/lib/.
		cp -r /etc/netopeer /var/.

		if [ ! -d "/dev/shm" ]; then
			mkdir -p "/dev/shm"
		fi

		echo "tmpfs            /dev/shm        tmpfs   defaults 0 0" >> /etc/fstab
		mount /dev/shm/

		# Step 1. check backup running config directory
		if [ ! -d "/data/netopeer/config" ]; then
			mkdir -p "/data/netopeer/config"
		fi

		# Step 2. start netopeer relate application
		killall -9 live-tool-daemon 2>/dev/null
		killall -9 nc-wd 2>/dev/null

		live-tool-daemon &
		nc-wd 2>/dev/console 1>/dev/console &
		renice -1 `pidof nc-wd`

		exit 0
		;;

	stop)
		killall ${PROCESS##*/}
		exit 0
		;;

	*)
		echo "$0: unrecognized option $1"
		exit 1
		;;
esac

