#!/bin/sh
# XXX: MUST umount the disk before sysupgrade to avoid data loss

PID=$(pgrep smbd)
dir=`grep path /etc/samba/smb.conf | awk 'BEGIN {FS="= "} {print $2}'`
dev=`cat /proc/mounts | grep "$dir" | awk 'BEGIN {FS=" "} {print $1}'`
if [ "$PID" != "" ]; then
    echo "$1: STOP samba ..." > /dev/console
    /etc/init.d/smbd.sh stop
fi
#if [ -d $dir ]d; then
    echo "$1: UMOUNT $dev ..." > /dev/console
    umount $dir
    echo "============================="
    cat /proc/mounts | grep "$dev"
    echo "============================="
#fi

