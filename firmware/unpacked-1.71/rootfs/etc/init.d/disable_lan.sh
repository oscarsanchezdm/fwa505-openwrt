#!/bin/sh
case "$1" in
	start)
		echo "START disable Lan..."
		switch phy cl22 w 0 0 0x1940
		switch phy cl22 w 1 0 0x1940
#		mii_mgr -s -p 2 -r 0 -v 0x1940
#		mii_mgr -s -p 3 -r 0 -v 0x1940
		exit 0
		;;

	reload)
		echo "START enable Lan..."
#		mii_mgr -s -p 0 -r 0 -v 0x1940
#		mii_mgr -s -p 1 -r 0 -v 0x1940
#		mii_mgr -s -p 2 -r 0 -v 0x1940
#		mii_mgr -s -p 3 -r 0 -v 0x1940
#		sleep 1
		switch phy cl22 w 0 0 0x1040
		switch phy cl22 w 1 0 0x1040
#		mii_mgr -s -p 2 -r 0 -v 0x1040
#		mii_mgr -s -p 3 -r 0 -v 0x1040
		exit 0
		;;	

	stop)
		echo "START enable Lan and Wan..."
		switch phy cl22 w 0 0 0x1040
		switch phy cl22 w 1 0 0x1040
#		mii_mgr -s -p 2 -r 0 -v 0x1040
#		mii_mgr -s -p 3 -r 0 -v 0x1040
		exit 0
		;;

	lan_63381)
#		do nothing
		exit 0
		;;

	*)
		echo "$0: unrecognized option $1"
		exit 1
		;;

esac

