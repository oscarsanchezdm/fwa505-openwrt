#!/bin/sh

# This script is used for some module (f/w upgrade), which may not have syslog-ng running,
# and provide a generic entry log point for shell scripts.

# $1: special tag for log
# $2: Log level.  Follow std-unix syslog, check "man syslog" or google
# $3: Log message.
# $4: Used for decide if you need to write to specific file. 
#    If $4 only assign filename, file will be written into NVLOG_PATH.
#    And log Format will be handled by this script.


## NVLOG_PATH should be same from zcfg_common.h 
XLOG_PATH=/xlog
NVLOG_PATH=${XLOG_PATH}/NVLOG
INDEX_FILE=${XLOG_PATH}/config.cfg

if [ ! -f $INDEX_FILE ]; then
	echo "index,0001" > $INDEX_FILE
fi

# LOG rotate will be handled by crontab, with /etc/logrotate.d/nvlog.conf

if [ $# -eq 3 ]; then
	/usr/bin/logger -t "$1" -p "local1.$2" "$3"
elif [ $# -eq 4 ]; then

	if [ ! -d $NVLOG_PATH ]; then
		mkdir -p $NVLOG_PATH
	fi

	if [ `dirname $4` = "." ]; then
		LOGFILE=${NVLOG_PATH}/$4
	else
		LOGFILE=$4
	fi

	COUNT=`grep index $INDEX_FILE | awk -F, '{print $2}' | sed s/[[:space:]]//g`
	DATE=`date '+%m/%d %H:%M:%S'`
	echo "[${DATE}] $2 $1: ($COUNT)$3" >> "${LOGFILE}"
	
	if [ "$2" = "err" ]; then
		echo "[${DATE}] $2 $1: ($COUNT)$3"
	fi
else
	echo "arg = '$*'"
	echo "Usage: [$0] [TAG] [LOG LEVEL] [Message] <target file, keep empty to syslog>"
	echo "Example to syslog: $0 'gui' 'debug' 'GUI is running'"
	echo "        to   file: $0 'system' 'info' 'system is rebooting' 'system.log'"
	echo "LOG LEVEL strings: 'emerg', 'alert', 'crit', 'err', 'warning', 'notice', 'info', 'debug'"
fi
