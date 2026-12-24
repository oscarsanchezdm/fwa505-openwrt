#!/bin/sh

PID_FILE=/tmp/netopeer_arping.pid
SUB_PID_FILE=/tmp/sub_netopeer_arping.pid
LOG_FILE=/tmp/nebula_arping_result
ARPING_BIN=/usr/bin/arping

echo $$ > ${PID_FILE}

if [ $3 == "1" ]; then
	arping $1 -I $2 -b -w 2 -c 1 > ${LOG_FILE} 2>&1 &
	ps |grep arping | grep $1 | cut -d " " -f 2 > ${SUB_PID_FILE}
else
	arping $1 -I $2 -b -w 2 -c 1 -D -f > ${LOG_FILE} 2>&1 &
	ps |grep arping | grep $1 | cut -d " " -f 2 > ${SUB_PID_FILE}
fi

rm -f ${PID_FILE} 2>&1 > /dev/null

exit 0
