#!/bin/sh

PID_FILE=/tmp/netopeer_ping.pid
SUB_PID_FILE=/tmp/sub_netopeer_ping.pid
LOG_FILE=/tmp/nebula_ping_result
PING_BIN=/usr/bin/nebula_ping

echo $$ > ${PID_FILE}

MODE="$1"

if [ "$MODE" = "ipv4" ]; then
	${PING_BIN} -c 1 -w 2 8.8.8.8 |grep 'received' |awk '{print $4}' > ${LOG_FILE} 2>&1
	echo $! > ${SUB_PID_FILE}
elif [ "$MODE" = "ipv6" ]; then
	${PING_BIN} -6 -c 1 -w 2 2001:4860:4860::8888 |grep 'received' |awk '{print $4}' > ${LOG_FILE} 2>&1
	echo $! > ${SUB_PID_FILE}
else
	echo "Usage: $0 ipv4|ipv6" > /dev/console
	exit 1
fi

rm -f ${PID_FILE} 2>&1 > /dev/null

exit 0
