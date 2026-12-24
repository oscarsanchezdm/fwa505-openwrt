#!/bin/sh

. /usr/share/libubox/jshn.sh

apn_data=`(mipc_wan_cli --apn_provision_by_sim)`
[ -z "$apn_data" ] && return
json_load "$apn_data"
json_get_var apn apn
# logger -t apn "apn is $apn"
# [ -z "$apn" ] && return

json_get_var auth_type auth_type
json_get_var user user
json_get_var password password
json_get_var protocol protocol
json_get_var iaapn iaapn
json_get_var iaprotocol iaprotocol
json_get_var rattype rattype
json_get_var plmn plmn

# logger -t apn "$1 & $plmn"
# [ "$plmn" = $1 ] && return

uci batch <<-EOF
	set network.wan.proto='mipc'
	set network.wan.ifname="ccmni"
	set network.wan6.ifname="ccmni"
	set network.wan.apn="$apn"
	set network.wan.auth="$auth_type"
	set network.wan.username="$user"
	set network.wan.password="$password"
	set network.wan.iptype="$protocol"
	set network.wan.iaapn="$iaapn"
	set network.wan.iaiptype="$iaprotocol"
	set network.wan.rattype="$rattype"
	set network.wan.plmn="$plmn"

	commit network
EOF
ifup wan

