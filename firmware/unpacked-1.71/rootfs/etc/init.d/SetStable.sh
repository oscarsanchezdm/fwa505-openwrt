## This script will be called by beremoteMgmtPassthru.
## Referenced from NR5101

echo "CALL pending daemons after backend intialization" > /dev/console

## simple check for wwanbackupd.
if [ -f /sbin/wwanbackupd ]; then
	/sbin/wwanbackupd &
fi

## check if samba is running when /mnt/sda1 is mounted
touch /tmp/BackendReady
PID=$(pgrep smbd)
dir=`grep path /etc/samba/smb.conf | awk 'BEGIN {FS="= "} {print $2}'`
dev=`cat /proc/mounts | grep "$dir" | awk 'BEGIN {FS=" "} {print $1}'`
if [ "$PID" == "" -a -d $dir -a "$dev" != "" ]; then
    echo "$0: start samba ..." > /dev/console
    /etc/init.d/smbd.sh start
fi
