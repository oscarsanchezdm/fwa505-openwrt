#!/bin/sh
RUN=1
PROCESS="/usr/bin/wapp"
PROCESS_ARG="-d1 -v2 $1 $2 $3 $4 $5 $6 $7 $8 $9"

PROCESS_PID=
kill_process() {
        trap '' INT TERM QUIT
        echo "stop ${PROCESS}......."
        # killall -9 wapp
        RUN=0
        exit
}
trap 'kill_process' INT TERM QUIT

while [ $RUN == 1 ]
do
        command=`pidof wapp`
        if [ -z $command ]; then
                killall -9 wapp
                echo "${PROCESS} restart....."
                exec ${PROCESS} ${PROCESS_ARG} &
                PROCESS_PID=$!
        fi
        sleep 2
done