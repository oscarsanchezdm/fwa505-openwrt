#!/bin/sh
RUN=1
PROCESS_mapd="/usr/bin/mapd"
PROCESS_p1905="/usr/bin/p1905_managerd"
PROCESS_wapp="/usr/bin/wapp"

cmd_exec="/usr/bin/EasyMesh_openwrt.sh"
kill_process() {
        trap '' INT TERM QUIT
        echo "EasyMesh_watchdog.sh stop ${PROCESS_mapd} ${PROCESS_p1905} ${PROCESS_wapp}......."
        # killall -9 mapd
        RUN=0
        exit
}
trap 'kill_process' INT TERM QUIT

while [ $RUN == 1 ]
do
        map_pid=`pidof mapd`
        p1905_pid=`pidof p1905_managerd`
        wapp_pid=`pidof wapp`
        
#        echo "111 map_pid=$map_pid p1905_pid=$p1905_pid wapp_pid=$wapp_pid"
        if [ -z $map_pid ] || [ -z $p1905_pid ] || [ -z $wapp_pid ]; then
                killall -9 mapd
                killall -9 p1905_managerd
                killall -9 wapp
                sleep 3
                echo "EasyMesh restart....."
                exec ${cmd_exec} $1 $2 $3 $4 $5 $6 $7 &
                sleep 10
                echo "EasyMesh restart End..... "
        fi
                sleep 2
#                map_pid=`pidof mapd`
#                p1905_pid=`pidof p1905_managerd`
#                wapp_pid=`pidof wapp`
#                echo "2222 map_pid=$map_pid p1905_pid=$p1905_pid wapp_pid=$wapp_pid"
        
done