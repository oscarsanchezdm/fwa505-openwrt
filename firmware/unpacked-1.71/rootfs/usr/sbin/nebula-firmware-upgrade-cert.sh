#!/bin/sh

ZNET_BUILDIN_CACERT="/etc/netopeer/cert/cacert.buildin.pem"
ZNET_CACERT="/data/netopeer/cacert.pem"
ZNET_CACERT_CSUM="/data/netopeer/cacert.pem.csum"
DEBUG_FILE="/tmp/cacert_deploy.log"

date +%Y/%m/%d-%H:%M:%S >> $DEBUG_FILE

echo "BUILDIN_CA=$ZNET_BUILDIN_CACERT" >> $DEBUG_FILE
echo "CACERT=$ZNET_CACERT" >> $DEBUG_FILE

if [ ! -e ${ZNET_CACERT} ]; then
	echo "$ZNET_CACERT doesn't exist, deploy $ZNET_BUILDIN_CACERT." >> $DEBUG_FILE
	rm -f ${ZNET_CACERT_CSUM} >> $DEBUG_FILE 2>&1
	cp -fp ${ZNET_BUILDIN_CACERT} ${ZNET_CACERT} >> $DEBUG_FILE 2>&1
else
	echo "$ZNET_CACERT existed, continue validation." >> $DEBUG_FILE
fi

#Check cacert.pem
echo "Get csum of $ZNET_CACERT..." >> $DEBUG_FILE
DEPLOY=`openssl sha256 $ZNET_CACERT 2>>$DEBUG_FILE|awk '{print $2}'`

if [ -e ${ZNET_CACERT_CSUM} ];then
	CHECKS=`cat ${ZNET_CACERT_CSUM}`
else
	echo "${ZNET_CACERT_CSUM} doesn't existed, compare with build-in ca bundle." >> $DEBUG_FILE
	CHECKS=`openssl sha256 $ZNET_BUILDIN_CACERT|awk '{print $2}'`
fi

if [ -z ${DEPLOY} ];then
	#openssl broken or ca bundle unexpectedly disappeared, hardly happen.
	DEPLOY="openssl_cmd_failed_or_cacert.pem_disappeard"
fi

if [ -z ${CHECKS} ];then
	#cacert.pem.csum existed but empty, hardly happen.
	CHECKS="cacert.pem.csum_is_empty"
fi

echo "DEPLOY=${DEPLOY}" >> $DEBUG_FILE
echo "CHECKS=${CHECKS}" >> $DEBUG_FILE

if [ ${DEPLOY} != ${CHECKS} ]; then
	echo "$ZNET_CACERT damaged, recover by $ZNET_BUILDIN_CACERT" >> $DEBUG_FILE
	rm -f ${ZNET_CACERT} >> $DEBUG_FILE 2>&1
	rm -f ${ZNET_CACERT_CSUM} >> $DEBUG_FILE 2>&1
	cp -f ${ZNET_BUILDIN_CACERT} ${ZNET_CACERT} >> $DEBUG_FILE 2>&1
	echo "If the obstacle remains, try reboot again." >> $DEBUG_FILE
else
	echo "Valid ${ZNET_CACERT}" >> $DEBUG_FILE
fi
