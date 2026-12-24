#!/bin/sh

MONITOR_DIR="/data/dev_mor"
MONITOR_ENABLE="/data/dev_mor/enable"
MONITOR_LIST="/data/dev_mor/device_monitor_list"
MONITOR_INTERVAL_FILE="/data/dev_mor/interval"
RESULT_FILE="/tmp/device_monitor_result"
TEMP_RESULT="/tmp/temp_result"
DRAFT_FILE="/tmp/draft.txt"
TEMP_ARPING_MAX="/tmp/dev_mor_max"
TEMP_ARPING_MIN="/tmp/dev_mor_min"
TEMP_ARPING_TOTAL="/tmp/dev_mor_total"
TEMP_ARPING_COUNT="/tmp/dev_mor_count"
#MAX_KEEP_RECORD=144
MAX_KEEP_TIME=86400
ARPING_STATIC_BRIDGE="br0"
DETECTION_TYPE=$1
MONITOR_DEFAULT_INTERVAL=600
EMPTY_LIST_INTERVAL=5
DETECTION_COUNT=3
DETECTION_TIME=5
LOCK_FILE="/tmp/device_monitor_sh.lock"
DETECTION_LOGK_FILE="/tmp/devmor_run.lock"
ONE_SHOOT_ZYSH_ENABLE="/var/zysh_devmor_enable"
ONE_SHOOT_ZYSH_DISABLE="/var/zysh_devmor_disable"
ONE_SHOOT_ZYSH_ADD="/var/zysh_devmor_add"
ONE_SHOOT_ZYSH_DEL="/var/zysh_devmor_del"
ONE_SHOOT_ZYSH_FLUSH="/var/zysh_devmor_flush"
ONE_SHOOT_ZYSH_INTERVAL="/var/zysh_devmor_interval"
NTP_SYNC_DONE_FILE="/tmp/nebula_ntp_status"
DEVMOR_LOG_FILE="/var/devmor.log"
# default 100KB
DEVMOR_LOG_LIMIT_SIZE=102400
DEVMOR_TRUE=0
DEVMOR_FALSE=1

# RTT key word not difference. need check platform ping result then fill it.
# mobile router
RTT="round-trip"
# QCA
#RTT="rtt"

function log() {
	while true
	do
		LOG_FILE_SIZE=`wc -c ${DEVMOR_LOG_FILE} | awk '{print $1}'`
		if [ $LOG_FILE_SIZE -ge $DEVMOR_LOG_LIMIT_SIZE ]; then
			sed -i '1d' ${DEVMOR_LOG_FILE}
		else
			break
		fi
	done
	LOG_T=$(date "+%D %T")
	echo "$LOG_T [${0##*/} ($$) $1] $2" >> ${DEVMOR_LOG_FILE}
}

lock() {
	while true
	do
		if [ ! -f "${LOCK_FILE}" ]; then
			touch ${LOCK_FILE}
			log $LINENO "lock starts: NOW = $(date)"
			return
		fi
		sleep 1
	done
}

function unlock() {
	log $LINENO "unlock ends: NOW = $(date)"
	rm -rf ${LOCK_FILE}
	exit
}

function handle_sigterm() {
	log $LINENO "catch SIGTERM signal"
	rm -rf ${LOCK_FILE}
	exit
}

function handle_zysh_enable() {
	if [ -f ${ONE_SHOOT_ZYSH_ENABLE} ]; then
		if [ ! -f ${MONITOR_ENABLE} ]; then
			touch ${MONITOR_ENABLE}
			CHECK_INTERVAL=0
			log $LINENO "zysh enable devmor"
		fi
		rm -rf ${ONE_SHOOT_ZYSH_ENABLE}
	fi
}

function handle_zysh_disable() {
	if [ -f ${ONE_SHOOT_ZYSH_DISABLE} ]; then
		if [ -f ${MONITOR_ENABLE} ]; then
			rm -rf ${MONITOR_ENABLE}
			CHECK_INTERVAL=0
			log $LINENO "zysh disable devmor"
		fi
		rm -rf ${ONE_SHOOT_ZYSH_DISABLE}
	fi
}

function handle_zysh_add() {
	if [ -f ${ONE_SHOOT_ZYSH_ADD} ]; then
		IP_ADD=`cat ${ONE_SHOOT_ZYSH_ADD}`
		EXIST=`cat ${MONITOR_LIST} | grep ${IP_ADD} | grep -v grep`
		if [ "${EXIST}" == "" ]; then
			echo ${IP_ADD} >> ${MONITOR_LIST}
			log $LINENO "zysh add ip: $IP_ADD"
		fi
		rm -rf ${ONE_SHOOT_ZYSH_ADD}
	fi
}

function handle_zysh_del() {
	if [ -f ${ONE_SHOOT_ZYSH_DEL} ]; then
		IP_DEL=`cat ${ONE_SHOOT_ZYSH_DEL}`
		sed -i "/${IP_DEL}/d" ${MONITOR_LIST}
		log $LINENO "zysh del ip: $IP_DEL"
		rm -rf ${ONE_SHOOT_ZYSH_DEL}
	fi
}

function handle_zysh_flush() {
	if [ -f ${ONE_SHOOT_ZYSH_FLUSH} ]; then
		rm -rf ${RESULT_FILE}
		log $LINENO "zysh flush result"
		rm -rf ${ONE_SHOOT_ZYSH_FLUSH}
	fi
}

function handle_zysh_interval() {
	if [ -f ${ONE_SHOOT_ZYSH_INTERVAL} ]; then
		sed -i "/^$/d" ${ONE_SHOOT_ZYSH_INTERVAL}
		MONITOR_INTERVAL=`cat ${ONE_SHOOT_ZYSH_INTERVAL}`
		echo -n $MONITOR_INTERVAL > ${MONITOR_INTERVAL_FILE}
		CHECK_INTERVAL=0
		log $LINENO "zysh set interval $MONITOR_INTERVAL"
		rm -rf ${ONE_SHOOT_ZYSH_INTERVAL}
	fi
}

function handle_mb_zysh_cmd() {
	handle_zysh_enable
	handle_zysh_disable
	handle_zysh_interval
	handle_zysh_add
	handle_zysh_del
	handle_zysh_flush
}

function handle_netopeer_trigger() {
	sed -i "/^$/d" ${MONITOR_INTERVAL_FILE}
	MONITOR_INTERVAL=`cat ${MONITOR_INTERVAL_FILE}`
	CHECK_INTERVAL=0
	log $LINENO "catch netopeer SIGUSER1 signal"
}

function devmor_launch_detection() {
	cat ${MONITOR_LIST} | while read -r entry;
	do
		[ -z "$entry" ] && continue

		log $LINENO "detect lan device: $entry"
		case "${DETECTION_TYPE}" in
			l3ping )
				ping -c ${DETECTION_COUNT} -w ${DETECTION_TIME} $entry > ${TEMP_RESULT}_$entry > ${TEMP_RESULT}_$entry &
			;;
			arping )
				# TODO: arping need specify particular bridge to send packet, we need to check br0 or br1
				#       In current, I use br0 to default.
				arping -c ${DETECTION_COUNT} -w ${DETECTION_TIME} -I ${ARPING_STATIC_BRIDGE} $entry > ${TEMP_RESULT}_$entry &
			;;
		esac
	done
}

function devmor_chk_detect_finish() {
	MAX_WAIT_TIME=30
	wait_times=0
	while true
	do
		case "${DETECTION_TYPE}" in
			l3ping )
				working=`ps | grep "ping -c ${DETECTION_COUNT}" | grep -v grep | wc -l`
			;;
			arping )
				working=`ps | grep "arping -c ${DETECTION_COUNT}" | grep -v grep | wc -l`
			;;
		esac

		if [ $working -ne 0 ]; then
			sleep 1
			wait_times=$(($wait_times+1))
			if [ $wait_times -ge $MAX_WAIT_TIME ]; then
				case "${DETECTION_TYPE}" in
					l3ping )
						killall -9 ping
						log $LINENO "ERROR: some ping zobie, kill them all"
					;;
					arping )
						killall -9 arping
						log $LINENO "ERROR: some arping zobie, kill them all"
					;;
				esac
				return $DEVMOR_FALSE
			else
				continue
			fi
		else
			break
		fi
	done
	return $DEVMOR_TRUE
}

function devmor_fifo_history_result() {
	while true
	do
		if [ ! -f ${RESULT_FILE} ]; then
			break
		fi

		sed -i "/^$/d" ${RESULT_FILE}

		RAWDATA_HEAD=`head -1 ${RESULT_FILE}`
		HISTORY_HEAD=`head -1 ${RESULT_FILE} | grep =====`
		if [ "$RAWDATA_HEAD" == "" ]; then
			break
		elif [ "$HISTORY_HEAD" != "" ]; then
			FIFO_HEAD_ms=`cat ${RESULT_FILE} | grep -m1 detect-epoch | awk -F ":" '{print $2}'`
			FIFO_HEAD_s=`expr $FIFO_HEAD_ms / 1000`
			FIFO_NOW_s=$(date +%s)
			FIFO_DIFF=`expr $FIFO_NOW_s - $FIFO_HEAD_s`
			if [ $FIFO_DIFF -gt $MAX_KEEP_TIME ]; then
				while true
				do
					sed -i '1d' ${RESULT_FILE}
					CURRENT_HEAD=`head -1 ${RESULT_FILE} | grep =====`
					if [ "$CURRENT_HEAD" != "" ]; then
						break
					fi
				done
				log $LINENO "history exceed 24hrs, fifo top record"
			else
				break
			fi
		else
			sed -i '1d' ${RESULT_FILE}
			log $LINENO "unexpect raw data, correct it."
		fi
	done
}

function devmor_l3ping_detction() {
	survive=`cat ${TEMP_RESULT}_${1} | grep ttl= | wc -l`
	if [ $survive -gt ${DETECTION_COUNT} ]; then
		log $LINENO "found too much ping reply ${survive}, correct to ${DETECTION_COUNT}"
		survive=${DETECTION_COUNT}
	fi
	loss=`expr ${DETECTION_COUNT} - $survive`
	loss_ratio=$(awk "BEGIN{print $loss/$DETECTION_COUNT }" | awk '{printf "%.1f", $0}')
	loss_persentage=$(awk "BEGIN{print $loss_ratio*100 }")
	echo -n "$1;" >> ${RESULT_FILE}
	if [ $survive -gt 0 ]; then
		echo -n "true;" >> ${RESULT_FILE}
		min=`cat ${TEMP_RESULT}_$1 | grep ${RTT} | awk -F " " '{print $4}' | awk -F "/" '{print $1}'`
		max=`cat ${TEMP_RESULT}_$1 | grep ${RTT} | awk -F " " '{print $4}' | awk -F "/" '{print $2}'`
		avg=`cat ${TEMP_RESULT}_$1 | grep ${RTT} | awk -F " " '{print $4}' | awk -F "/" '{print $3}'`
		echo -n "$min;" >> ${RESULT_FILE}
		echo -n "$max;" >> ${RESULT_FILE}
		echo -n "$avg;" >> ${RESULT_FILE}
		echo "$loss_persentage" >> ${RESULT_FILE}
		log $LINENO "result: $1 true $min $max $avg $loss_persentage"
	else
		echo -n "false;" >> ${RESULT_FILE}
		echo -n "0;" >> ${RESULT_FILE}
		echo -n "0;" >> ${RESULT_FILE}
		echo -n "0;" >> ${RESULT_FILE}
		echo "$loss_persentage" >> ${RESULT_FILE}
		log $LINENO "result: $1 false 0 0 0 100"
	fi
	rm -rf ${TEMP_RESULT}_$1
}

function devmor_arping_detection() {
	survive=`cat ${TEMP_RESULT}_${1} | grep "Unicast reply" | wc -l`
	if [ $survive -gt ${DETECTION_COUNT} ]; then
		log $LINENO "found too much arp reply ${survive}, correct to ${DETECTION_COUNT}"
		survive=${DETECTION_COUNT}
	fi
	loss=`expr ${DETECTION_COUNT} - ${survive}`
	loss_ratio=$(awk "BEGIN{print $loss/$DETECTION_COUNT }" | awk '{printf "%.1f", $0}')
	loss_persentage=$(awk "BEGIN{print $loss_ratio*100 }")
	echo -n "$1;" >> ${RESULT_FILE}
	if [ $survive -gt 0 ]; then
		echo -n "true;" >> ${RESULT_FILE}
		cat ${TEMP_RESULT}_$1 | grep "Unicast reply" | awk '{print $6}' > ${DRAFT_FILE}
		sed -i 's/ms//g' ${DRAFT_FILE}
		min=10000
		max=0
		avg=0
		total=0
		i=0
		cat ${DRAFT_FILE} | while read -r ms;
		do
			if [ `expr $ms \> $max` -eq 1 ]; then
				max=$ms
				echo "$max" > ${TEMP_ARPING_MAX}
			fi
			if [ ! -f ${TEMP_ARPING_MIN} ]; then
				echo "$ms" > ${TEMP_ARPING_MIN}
			elif [ `expr $min \> $ms` -eq 1 ]; then
				min=$ms
				echo "$min" > ${TEMP_ARPING_MIN}
			fi
			total=$(awk "BEGIN{print $total+$ms }")
			echo "$total" > ${TEMP_ARPING_TOTAL}
			i=$(($i+1))
			echo "$i" > ${TEMP_ARPING_COUNT}
		done
		MX=`cat ${TEMP_ARPING_MAX}`
		MN=`cat ${TEMP_ARPING_MIN}`
		TO=`cat ${TEMP_ARPING_TOTAL}`
		CO=`cat ${TEMP_ARPING_COUNT}`
		avg=$(awk "BEGIN{print $TO/$CO }" | awk '{printf "%.3f", $0}')
		echo -n "$MN;" >> ${RESULT_FILE}
		echo -n "$MX;" >> ${RESULT_FILE}
		echo -n "$avg;" >> ${RESULT_FILE}
		echo "$loss_persentage" >> ${RESULT_FILE}
		log $LINENO "result: $1 true $MN $MX $avg $loss_persentage"
		rm -rf ${TEMP_ARPING_MAX}
		rm -rf ${TEMP_ARPING_MIN}
		rm -rf ${TEMP_ARPING_TOTAL}
		rm -rf ${TEMP_ARPING_COUNT}
		rm -rf ${DRAFT_FILE}
	else
		echo -n "false;" >> ${RESULT_FILE}
		echo -n "0;" >> ${RESULT_FILE}
		echo -n "0;" >> ${RESULT_FILE}
		echo -n "0;" >> ${RESULT_FILE}
		echo "$loss_persentage" >> ${RESULT_FILE}
		log $LINENO "result: $1 false 0 0 0 100"
	fi
	rm -rf ${TEMP_RESULT}_$1
}

function devmor_write_result() {
	# insert seprate symbol
	echo "==================================================" >> ${RESULT_FILE}

	sec_timestamp=`date +%s`
	msec_timestamp=`expr $sec_timestamp \* 1000`
	echo "detect-epoch:$msec_timestamp" >> ${RESULT_FILE}

	cat ${MONITOR_LIST} | while read -r line;
	do
		[ -z "$line" ] && continue

		case "${DETECTION_TYPE}" in
			l3ping )
				devmor_l3ping_detction $line
			;;
			arping )
				devmor_arping_detection $line
			;;
		esac
	done
}

function devmor_bootup_delay() {
	BOOTUP_ST=$(date +%s)
	log $LINENO "start bootup delay"
	while true
	do
		if [ -f $NTP_SYNC_DONE_FILE ]; then
			BOOTUP_ED=$(date +%s)
			BOOTUP_ELP=`expr $BOOTUP_ED - $BOOTUP_ST`
			if [ $BOOTUP_ELP -ge 300 ]; then
				break
			fi
		else
			log $LINENO "NTP not sync, wait..."
		fi
		sleep 1
		handle_mb_zysh_cmd
	done
	log $LINENO "end bootup delay"
}

# Main
lock
trap 'handle_sigterm' SIGTERM
trap 'handle_sigterm' SIGABRT
trap 'handle_sigterm' SIGINT
trap 'handle_netopeer_trigger' SIGUSR1
# reserve for furture use
#trap 'handle_xxxx_xxxx' SIGUSR2
# system limitation, can't catch kill signal
#trap 'handle_sigterm' SIGKILL

if [ "${DETECTION_TYPE}" == "" ]; then
	DETECTION_TYPE="arping"
	log $LINENO "no specify detection type, set default arping"
fi

if [ -f ${MONITOR_INTERVAL_FILE}  ]; then
	sed -i "/^$/d" ${MONITOR_INTERVAL_FILE}
	MONITOR_INTERVAL=`cat ${MONITOR_INTERVAL_FILE}`
	log $LINENO "read interval file, set interval: $MONITOR_INTERVAL"
else
	MONITOR_INTERVAL=${MONITOR_DEFAULT_INTERVAL}
	echo -n ${MONITOR_DEFAULT_INTERVAL} > ${MONITOR_INTERVAL_FILE}
	log $LINENO "no interval file, set default interval: $MONITOR_INTERVAL"
fi

if [ ! -d ${MONITOR_DIR} ]; then
	mkdir ${MONITOR_DIR}
	log $LINENO "create ${MONITOR_DIR} folder"
fi

# Avoid incorrect detection data
# Mobile router network may not ready in bootup.
# It may cause false live status of lan device.
# The graph will draw white-red-green color bar in CC.
# User will confuse this.
devmor_bootup_delay

ZYSH_START=$(date +%s)
DEVMOR_START=${ZYSH_START}
CHECK_INTERVAL=0
log $LINENO "start main function"
while true
do
	# Avoid CPU high
	sleep 1

	NOW=$(date +%s)
	ZYSH_ELAPSED=`expr $NOW - $ZYSH_START`
	DEVMOR_ELAPSED=`expr $NOW - $DEVMOR_START`

	# mobile router can't access /data/dev_mor/enable,
	# so zysh cli use handle_zysh_enable and handle_zysh_disable to control function
	if [ $ZYSH_ELAPSED -ge 1 ]; then
		handle_mb_zysh_cmd
		ZYSH_START=$NOW
	fi

	if [ $DEVMOR_ELAPSED -ge $CHECK_INTERVAL ]; then
		# check function enable/disable
		if [ ! -f ${MONITOR_ENABLE} ]; then
			# check function enable after 60s
			CHECK_INTERVAL=60
			DEVMOR_START=$NOW
			log $LINENO "function disable, sleep ${CHECK_INTERVAL}s"
			continue
		fi

		# touch Detction LOCK
		touch $DETECTION_LOGK_FILE

		# remove unnecessary empty line, avoid cat whie read error(include new line symbol'\n')
		sed -i "/^$/d" ${MONITOR_LIST}

		# check device monitor list exist and not empty
		# -f check file exist
		# -s check file non-empty
		if [[ -f ${MONITOR_LIST} ]] && [[ -s ${MONITOR_LIST} ]]; then
			# launch detection
			devmor_launch_detection
			log $LINENO "lauch detection done"

			# check detection finish
			devmor_chk_detect_finish
			ret=$?
			if [ $ret -eq $DEVMOR_FALSE ]; then
				# some ping zombie, go around after 60s
				CHECK_INTERVAL=60
				DEVMOR_START=$NOW
				log $LINENO "ping zombie occur, wait ${CHECK_INTERVAL}s"
				# Remove Detection LOCK
				rm -rf $DETECTION_LOGK_FILE
				continue
			fi
			log $LINENO "check detection done"

			# Del old result entry which overflow 144 record
			devmor_fifo_history_result
			log $LINENO "fifo history done"

			# Write detection result into file
			devmor_write_result
			log $LINENO "write result done"
		fi
		# default time interval
		CHECK_INTERVAL=${MONITOR_INTERVAL}
		DEVMOR_START=$NOW
		log $LINENO "finish this around, wait ${CHECK_INTERVAL}s"

		# Remove Detection LOCK
		rm -rf $DETECTION_LOGK_FILE
	fi
done
log $LINENO "end main function"
unlock
