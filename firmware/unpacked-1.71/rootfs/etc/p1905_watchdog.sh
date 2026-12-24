#!/bin/sh
RUN=1
PROCESS="/usr/bin/p1905_managerd"
if [ $1 = "1" ]
then
PROCESS_ARG=" -r0 -f "/etc/map/1905d.cfg" -F "/etc/map/wts_bss_info_config""
else
PROCESS_ARG=" -r1 -f "/etc/map/1905d.cfg" -F "/etc/map/wts_bss_info_config""
fi

PROCESS_PID=
kill_process() {
        trap '' INT TERM QUIT
        echo "stop ${PROCESS}......."
        # killall -9 p1905_managerd
        RUN=0
        exit
}
trap 'kill_process' INT TERM QUIT

while [ $RUN == 1 ]
do
        command=`pidof p1905_managerd`
        if [ -z $command ]; then
                killall -9 p1905_managerd
                echo "${PROCESS} restart....."
                exec ${PROCESS} ${PROCESS_ARG} &
                PROCESS_PID=$!
        fi
        sleep 2
done