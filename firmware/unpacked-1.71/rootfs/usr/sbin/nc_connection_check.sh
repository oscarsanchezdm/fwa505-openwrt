#!/bin/sh
PATH=/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin:$PATH

#Connection target
#TARGET=d.nebula.zyxel.com
TARGET=$2

#Check tool
PING_BIN=/usr/bin/paping
#Check log
LOG_PATH=/tmp/nc_conn_dbg
LOG_FILE="${LOG_PATH}"/nc_dbg_$1.log
PID_FILE=/var/run/nc_$1_check.pid
SUB_PID_FILE=/var/run/nc_sub_$1_check.pid
TMP_BUF=/tmp/nc_dbg_$1.tmp

# 100 KB
LOG_MAX=102400

if [ $# -lt 1 ]; then
	echo "$(date) Invalid args for $0 to operate."
	exit -1;
fi

if [ $1 != traceroute ] && [ $1 != tcpping ]; then
	echo "unexpected $1 catched!"
	exit -1
fi

if [ -f ${PID_FILE} ]; then
	PID=`cat ${PID_FILE}`
	PID_EXIST=`kill -0 ${PID} 2>&1`
	if [ -z "${PID_EXIST}" ]; then
		#Script already operating.
		exit 0
	fi
fi

echo $$ > ${PID_FILE}

if [ -f ${LOG_FILE} ]; then
	FILE_SIZE=`ls -al ${LOG_FILE} | awk '{print $5}'`

	if [ ${FILE_SIZE} -ge ${LOG_MAX} ]; then
		echo ">>> $(date) File size of $1 log hit the limit. <<<"  > ${TMP_BUF}
		cat ${LOG_FILE}|tail -n 500 >> ${TMP_BUF}
		rm -f ${LOG_FILE} 2>&1 > /dev/null
		mv -f ${TMP_BUF} ${LOG_FILE}
	fi
else
	if [ ! -d ${LOG_PATH} ]; then
		mkdir ${LOG_PATH}
	fi
fi

# This is Internal wait time
sleep 15

while true
do
	date >> ${LOG_FILE} 2>&1

	if [ $1 == traceroute ]; then
		if echo "${TARGET}" | grep -Eq '^([0-9]{1,3}\.){3}[0-9]{1,3}$'; then
			traceroute ${TARGET} -I -m 64 -q 3 -w 3 >> ${LOG_FILE} 2>&1 & JOB_PID=$!
		elif echo "${TARGET}" | grep -Eq '^[0-9a-fA-F:]+$'; then
			traceroute -6 ${TARGET} -I -m 64 -q 3 -w 3 >> ${LOG_FILE} 2>&1 & JOB_PID=$!
		fi

		echo $JOB_PID > ${SUB_PID_FILE}
		wait $!
		JOB_RET=$?
		if [ $JOB_RET != 0 ]; then
			exit 0
		fi
		
		date >> ${LOG_FILE} 2>&1
		echo -e "traceroute command completed, wait 600s...\n" >> ${LOG_FILE}
	elif [ $1 == tcpping ]; then
		if [ $3 != 0 ]; then
			${PING_BIN} ${TARGET} -p $3 -c 1 -t 189000 --nocolor >> ${LOG_FILE} 2>&1 & JOB_PID=$!
			echo $JOB_PID > ${SUB_PID_FILE}
			wait $!
		else
			${PING_BIN} ${TARGET} -p 4335 -c 1 -t 189000 --nocolor >> ${LOG_FILE} 2>&1 & JOB_PID=$!
			echo $JOB_PID > ${SUB_PID_FILE}
			wait $!

			${PING_BIN} ${TARGET} -p 6667 -c 1 -t 189000 --nocolor >> ${LOG_FILE} 2>&1 & JOB_PID=$!
			echo $JOB_PID > ${SUB_PID_FILE}
			wait $!
		fi

		date >> ${LOG_FILE} 2>&1
		echo -e "tcpping command completed, wait 600s...\n" >> ${LOG_FILE}
	fi
	
	FILE_SIZE=`ls -al ${LOG_FILE} | awk '{print $5}'`

	if [ ${FILE_SIZE} -ge ${LOG_MAX} ]; then
		echo ">>> $(date) File size of $1 log hit the limit. <<<"  > ${TMP_BUF}
		cat ${LOG_FILE}|tail -n 500 >> ${TMP_BUF}
		rm -f ${LOG_FILE} 2>&1 > /dev/null
		mv -f ${TMP_BUF} ${LOG_FILE}
	fi

	sleep 600 & JOB_PID=$!
	echo $JOB_PID > ${SUB_PID_FILE}
	wait $!
	JOB_RET=$?
	if [ $JOB_RET != 0 ]; then
		exit 0
	fi
done

rm -f ${PID_FILE} 2>&1 > /dev/null
exit 0
