#!/bin/sh

export PATH=/home/bin:/home/scripts:/opt/bin:/bin:/sbin:/usr/bin:/usr/sbin
export LD_LIBRARY_PATH=/lib/public:/lib/private:/usr/lib:/lib

case "$1" in
    start)
        nice -n -1 /usr/sbin/ccd -d &
        exit 0
        ;;

    stop)
        killall ${PROCESS##*/}
        exit 0
        ;;

    *)
        echo "$0: unrecognized option $1"
        exit 1
        ;;
esac
