#!/bin/sh
#
#	@author Johnny.chen@zyxel.com.tw
#

PIDFILE=/tmp/zyMultiboot.pid
IFNAME=$2

if [ -f $PIDFILE ] ; then
	PID=`cat $PIDFILE`
	if [ -z "$PID" ] || [ ! -d /proc/$PID ] ; then
		rm -f $PIDFILE
	fi
fi

usage() {
	echo "Usage: $0 {start|stop}"
	exit 1
}

start() {
	ret=0
	if [ ! -f $PIDFILE ] ; then
		#/usr/script/multibootUpgLED.sh Start
		/sbin/zyMultiboot $IFNAME
		ret=$?
	fi
}	
	
stop() {
	if [ -f $PIDFILE ] ; then
		kill `cat $PIDFILE` > /dev/null 2>&1
		ret=$?
		rm -f $PIDFILE
	else
		ret=1
	fi
#	/usr/script/multibootUpgLED.sh Stop
}

case "$1" in
	warm)
		start
		exit 0
	;;
	start)
		echo -n "[Starting] zyMultiboot ... " >/dev/console
		start
	;;
	stop)
		echo -n "[Stoping] zyMultiboot ... " >/dev/console
		stop
	;;
	reload)
		echo -n "[Reloading] zyMultiboot ... " >/dev/console
		stop
		if [ $ret = 0 ] ; then
			sleep 1
		fi
		start
	;;
	*)
		usage
	;;
esac

if [ $ret = 0 ] ; then
	echo ".... done ...." >/dev/console
	exit 0
else
	echo ".... done ...." >/dev/console
	exit 1
fi
