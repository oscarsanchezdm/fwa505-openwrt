#!/bin/sh
#to put the fw publick key under rootfs(/etc/) with FW

case "$1" in
	start)
		echo "== soft link for pubkey =="
		ln -sf /rom/etc/pubKey.pem /data/pubKey.pem
		exit 0
		;;

	*)
		echo "unrecognized option $1, Usage: $0 {start}" > /dev/console
		exit 1
		;;

esac
