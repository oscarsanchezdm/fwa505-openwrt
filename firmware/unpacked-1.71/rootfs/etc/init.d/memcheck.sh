#!/bin/sh

echo "0 3 * * * /usr/sbin/memcheck -c 0 &" >> /etc/crontab
echo "3 3 * * * /usr/sbin/memcheck -d &" >> /etc/crontab
nice -n -1 /usr/sbin/memcheck -b &

