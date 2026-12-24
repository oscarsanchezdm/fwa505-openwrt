#!/bin/sh
RUN=1
PROCESS="/usr/bin/mapd"
PROCESS_ARG=" -d -I "/etc/map/mapd_cfg" -O "/etc/mapd_strng.conf""
PROCESS_PID=
kill_process() {
        trap '' INT TERM QUIT
        echo "stop ${PROCESS}......."
        # killall -9 mapd
        RUN=0
        exit
}
trap 'kill_process' INT TERM QUIT

while [ $RUN == 1 ]
do
        command=`pidof mapd`
        if [ -z $command ]; then
                killall -9 mapd
                echo "${PROCESS} restart....."
                exec ${PROCESS} ${PROCESS_ARG} &
                PROCESS_PID=$!
        fi
        sleep 2
done