#!/bin/sh

SYS_BASE="/sys/bus/usb/devices/usb*"
SYS_BLOCK="block"

SYS_BLOCK_LIST=$(find ${SYS_BASE}/ -name ${SYS_BLOCK})
SYS_UEVENT_LIST=""

# host
SYS_HOST_LIST=$(find ${SYS_BASE}*/ -maxdepth 1 -name uevent)
for host in ${SYS_HOST_LIST}
do
  host=${host%"uevent"}
  test "${SYS_BLOCK_LIST#*$host*}" != "$SYS_BLOCK_LIST" && echo "add" > ${host}/uevent
done;

sleep 1;

# block
for block in ${SYS_BLOCK_LIST}
do
  SYS_UEVENT_LIST=$(find ${block} -maxdepth 2 -name uevent)
done;

for block in ${SYS_UEVENT_LIST}
do
  echo "add" > ${block}
done;
