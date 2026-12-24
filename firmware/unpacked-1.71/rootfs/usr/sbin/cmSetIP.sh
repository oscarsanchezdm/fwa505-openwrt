#!/bin/sh

. /lib/functions.sh
. /lib/functions/network.sh
. /lib/netifd/netifd-proto.sh
. /usr/share/libubox/jshn.sh

proto_init_update "ccmni0" 1 1

proto_add_ipv4_address "10.10.10.5" "255.255.0.0"

proto_add_ipv4_route "0.0.0.0" "0" "10.10.10.1" "10.10.10.5"