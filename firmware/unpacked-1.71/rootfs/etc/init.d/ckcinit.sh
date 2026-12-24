#!/bin/sh

case "$1" in
	start)
		echo "Initialize certificates: " > /dev/console
		ckc -i > /dev/console
		;;

	*)
		echo "unrecognized option $1, Usage: $0 {start}" > /dev/console
		exit 1
		;;

esac
