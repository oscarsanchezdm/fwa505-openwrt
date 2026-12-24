#!/bin/sh

sleep 60
nice -n -1 lldpd -i -k -S EX5512-T0 -I eth* &
