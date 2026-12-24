#!/bin/sh

export PATH=/home/bin:/home/scripts:/opt/bin:/bin:/sbin:/usr/bin:/usr/sbin
export LD_LIBRARY_PATH=/lib/public:/lib/private:/usr/lib:/lib:/usr/lib/ebtables:/usr/lib/iptables

# link the wireless 2.4G profile
/bin/mkdir -p /etc/Wireless/RT2860AP
ln -s /etc/wireless/mediatek/mt7915.dbdc.b0.dat /etc/Wireless/RT2860AP/RT2860AP.dat

# link the wireless 5G profile
/bin/mkdir -p /etc/Wireless/RT2860AP_AC
ln -s /etc/wireless/mediatek/mt7915.dbdc.b1.dat /etc/Wireless/RT2860AP_AC/RT2860AP.dat

# QTN workaround solution
if [ -f /bin/soniq_start_stop_daemon ] ; then
	/bin/soniq_start_stop_daemon &
fi

PROCESS="/bin/zywifid_run.sh"
case "$1" in
	start)
		killall ${PROCESS##*/}
		exec ${PROCESS} &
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

