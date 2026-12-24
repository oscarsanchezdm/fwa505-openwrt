#!/bin/sh

export PATH=/home/bin:/home/scripts:/opt/bin:/bin:/sbin:/usr/bin:/usr/sbin
export LD_LIBRARY_PATH=/lib/public:/lib/private:/usr/lib:/lib:/usr/lib/ebtables:/usr/lib/iptables

EXEC_NAME=crond
EXEC_PATH=/usr/sbin
CRONTAB_DIR=/var/spool/cron/crontabs
CRONTAB_FILE=/etc/crontab
SHELL_LIST="/bin/sh /bin/ash"
DEFAULT_SHELL="$(grep '^root:' /etc/passwd | awk -F ':' '{print $NF}')"

start()
{
	local isFound=false

	if [ ! -d ${CRONTAB_DIR} ]; then 
		mkdir -m 755 -p $CRONTAB_DIR
	fi

	rm ${CRONTAB_FILE}
	# Set default shell (e.g. the default shell of root is /bin/false)
	for shell in ${SHELL_LIST}; do
		if [ "${DEFAULT_SHELL}" == "${shell}" ]; then
			isFound=true
			break
		fi
	done
	if [ ${isFound} == false ]; then
		echo "SHELL=/bin/sh" > ${CRONTAB_FILE}
	fi

	echo "SHELL=/bin/sh" >> /etc/crontab
	echo "PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin" >> /etc/crontab
	echo -e "" >> /etc/crontab


	# Combine all files from /etc/crontabs/* to ${CRONTAB_FILE}
	for i in /etc/crontab.x/*; do
		cat ${i} >> ${CRONTAB_FILE}
	done
	
	ln -s ${CRONTAB_FILE} ${CRONTAB_DIR}/root 2>/dev/null
	${EXEC_PATH}/${EXEC_NAME} -c ${CRONTAB_DIR} -b
}

stop()
{
	killall -9 ${EXEC_NAME}
}


case "${1}" in
	start)
		PID=$(pgrep "^${EXEC_NAME}\$")
		if [ "${PID}" == "" ] ; then
			start
		else
			echo 'crond is already running !!!'
		fi
		exit 0
		;;
	stop)
		stop
		exit 0
		;;
	restart)
		stop
		start
		exit 0
		;;
	*)
		echo "$(basename ${0}): unrecognized option ${1}"
		exit 1
		;;
esac
