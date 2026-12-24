#!/bin/sh
## Important Note: all output should redirect to file!!!
## Otherwise additional output will be affect backup.cgi's HTML content. 
## update event before system reboot would block reboot process, use with care

## $1: Reason / tag
##        periodic:  crontab periodic call
##        reboot:    system normal soft reboot
##        manual:    User-triggered event
##        bootup:    kernel panic cause bootup backup log
## $2: Used to specifiy additional reason when manual called, not triggered by system timer / event
## $COUNT: exported from caller.

# Limit debug file size, netstat command will keep print message while CPE under SYN attack
ulimit -f 10240

DebugFile=/var/SystemDebug.log.raw
DebugFinal=/var/log/SystemDebug.log

## Wifi related logs function for strings
BWString24G=""
BWString5G=""
ModeString=""

wlanBW24G() {
	
	BWString24G=""
	
	if [ "$1" == "40" ] && [ "$2" == "t" ]; then
		BWString24G="20/40MHz"
	elif [ "$1" == "40" ] && [ "$2" == "f" ]; then
		BWString24G="40MHz"
	else
		BWString24G="20MHz"
	fi
}

wlanBW5G() {
	BWString5G=""
	case $1 in
	  "20")
		BWString5G="20MHz"
		;;
	  "40")
		BWString5G="20/40MHz"
		;;
	  "80")
		BWString5G="20/40/80MHz"
		;;
	  "16")
		BWString5G="20/40/80/160MHz"
		;;		
	   *)   
		BWString5G=""
		;;
	esac	
}

wlanMode24G() {

	ModeString=""

	case $1 in
	  "\"11b\"")
		ModeString="802.11b"
		;;
	  "\"11g\"")
		ModeString="802.11g"
		;;
	  "\"11n\"")
		ModeString="802.11n"
		;;
	  "\"11bg\"")
		ModeString="802.11b/g"
		;;
	  "\"11bgn\"")
		ModeString="802.11b/g/n"
		;;
	  "\"11bgnax\"")
		ModeString="802.11b/g/n/ax"
		;;		
	   *)   
		ModeString=""
		;;
	esac
}

wlanMode5G() {

	ModeString=""

	case $1 in
	  "\"11a\"")
		ModeString="802.11a"
		;;
	  "\"11n\"")
		ModeString="802.11n"
		;;
	  "\"11ac\"")
		ModeString="802.11ac"
		;;
	  "\"11an\"")
		ModeString="802.11a/n"
		;;
	  "\"11nac\"")
		ModeString="802.11n/ac"
		;;
	  "\"11anac\"")
		ModeString="802.11a/n/ac"
		;;
	  "\"11anacax\"")
		ModeString="802.11a/n/ac/ax"
		;;	
	   *)   
		ModeString=""
		;;
	esac
}

## Remove old report file if exists
rm -f $DebugFile $DebugFinal

echo "Index / Reason: [$COUNT]/[$1][$2]" >> $DebugFile

if [ "$1" != "reboot" ] && [ "$1" != "bootup" ]; then
	if [ -f "/sbin/debug_project.sh" ]; then
. /sbin/debug_project.sh
	else
. /sbin/debug_default.sh	
	fi

	dumplog $1
else
	if [ -f "/sbin/debug_project_tiny.sh" ]; then
. /sbin/debug_project_tiny.sh
	else
. /sbin/debug_default.sh
	fi
	
	dumplog_tiny $1
fi

/sbin/log_filter.sh $DebugFile > $DebugFinal

rm -f $DebugFile

ulimit -f unlimited
