#!/bin/sh
## Reference example script for NR5103.
## For other product, please create your delta file in project folder.


case "$1" in
	"Start")
		echo "Starting Multiboot"
		#	zyledctl SYS_B on
		;;
	"Stop")
		echo "Closing Multiboot"
		#	zyledctl all off
		;;
	"success")
		# All done
		echo "Multiboot success"
		# C.Y.& TE said: turn on blue one when upgrade success.
		zyledctl SYS_B superfast
		;;
	"fail")
		echo "Multiboot exited with failure."
		zyledctl all off	
		;;
	"Proc")
		echo "Receiving data..."
		# Received 1st packet for multicast
		zyledctl SYS_B on
		;;
	"Upgrade")
		# All files received, upgrading
		echo "Upgrading..."
		zyledctl FW_UPGRADE superfast
		;;	
	*)
		echo "Not supported command $1"
		;;
esac
