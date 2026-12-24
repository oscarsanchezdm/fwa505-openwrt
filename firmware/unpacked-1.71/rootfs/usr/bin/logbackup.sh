#!/bin/sh
##  Main script to pack current log
## $1: Reason / filename tag, often would be 'periodic', 'manual', 'reboot', 'bootup'
## $2: Used to specifiy additional reason when manual called, not triggered by system timer / event
##     also used to replace final tar.gz filename tag

###############declare begin#############
#RAM path
RAM_LOG_PATH=/var/log/

#flash path
FLASH_LOG_PATH=/xlog/

#config file path
CFG_FILE=$FLASH_LOG_PATH"config.cfg"

#config. This will increase counter in $CFG_FILE
LOGCFG=/usr/bin/LogCfg

#Packed log files variable and pattern
DST_TAR=""
TIME=`date "+%Y%m%d%H%M%S"`
LOG_PATTERN="log.*.tar.gz"

# Flash log total size limitations  (unit=KBytes)
# 2021/01/13: set upperbound=100M, lowerbound=80M
# 2021/03/25: modify threshold upper=50M, lower=40M for backup log speed 
# 2025/10/31: Moved to logsize.sh
#LIMIT_UP=51200
#LIMIT_DW=40960

if [ -f "/usr/bin/logsize.sh" ]; then
source /usr/bin/logsize.sh
else
echo "Set limit upper/lower with default value." 
LIMIT_UP=51200
LIMIT_DW=40960
fi

#Log catgory and comments
LOG_TAG=SystemMaintenance
LOG_FILE=$FLASH_LOG_PATH/system.log
COMMENT="bigger than "$LIMIT_UP"k, delete log now."

# Counter in cfg file, default value
COUNT=0

# Web debug log
SYS_LOG="syslog.log"
SEC_LOG="security.log"

# DDNS debug log
DDNS_STATUS_FILE="ddns_status.log"
DDNS_TIME_FILE="ddns_status_time.log"

# Default FILETAG for error handling
FILETAG="default"

###############declare end#############

# Get flash log folder size, in KBytes.
# Only count log.x.tar.gz logs.
GetSzNum()
{
	CAPACITY=`du -hck $FLASH_LOG_PATH$LOG_PATTERN | grep total | awk '{print $1}'`	
	return
}

if [ ! -f $CFG_FILE ]; then
	# Initial case for new devices
	echo "index,0000 "> $CFG_FILE
fi

# Increase Log counter, and backup current log and system status. 
# System status will be dumped by debug.sh, with less log compared to normal case.
# "$1" -> used to identify why we need to backup log.

$LOGCFG
COUNT=`grep index $CFG_FILE | awk -F, '{print $2}' | sed s/[[:space:]]//g`

if [ -z "$2" ]; then
FILETAG="$1"
else
FILETAG="$2"
fi

DST_TAR="log.${COUNT}.${FILETAG}.${TIME}.tar.gz"

echo "[$COUNT][$1][$2] backup ${DST_TAR}" > /dev/console
export COUNT

## Generate SystemDebug.log debug report file.
## Send SIG_TERM if it is not finished in 60s
timeout 60 /sbin/debug.sh $1 $2

# Files/dirs pattern to be included for tar.gz 
FILE_LIST="*.log *.log.* tr69* dmesg*"
DIR_LIST="mesh"

cd $RAM_LOG_PATH
tar -zcf $FLASH_LOG_PATH$DST_TAR $FILE_LIST $DIR_LIST 2>/dev/null

# Flush logs, and delete rotate logs after backup
for f in *.log
do
	# Skip flushing logs from Web debug log and ddns debug log
	if [ "$f" != "$SYS_LOG" ] && [ "$f" != "$SEC_LOG" ] && [ "$f" != "$DDNS_STATUS_FILE" ] && [ "$f" != "$DDNS_TIME_FILE" ];
	then
		> $f
	fi
done
rm -f *.log.*

for d in ${DIR_LIST}
do
        if [ -d "$d" ]; then
                for f in $d/*.log
                do
                        > $f
                done
                rm -f $d/*.log.*
        fi
done

# Delete temp report file
rm -f SystemDebug.log

# Get current flash log total size
GetSzNum

# Log File name to be deleted
DLT_FILE=""

# If flash log total size > $LIMIT_UP, delete oldest files until total size < $LIMIT_DW
if [[ $CAPACITY -gt $LIMIT_UP ]]; then
	nvlog.sh "${LOG_TAG}" info "${COMMENT}" "${LOG_FILE}"
	FILE_LIST=`ls -l $FLASH_LOG_PATH$LOG_PATTERN | awk '{print $9}' | sort -n -k 2 -t .`
	for file in $FILE_LIST
	do
		if [[ $CAPACITY -gt $LIMIT_DW ]]; then
			#echo "still bigger than "$LIMIT_DW" K, delete the oldest $file"
			rm $file
			GetSzNum
		else
			#echo "after delete, lower than $LIMIT_DW K now, jump out."
			break
		fi
	done
else
	#nvlog.sh "${LOG_TAG}" info "currentsize=$CAPACITY" "${LOG_FILE}"
	echo "lower than "$LIMIT_UP"k, do nothing." 
fi
