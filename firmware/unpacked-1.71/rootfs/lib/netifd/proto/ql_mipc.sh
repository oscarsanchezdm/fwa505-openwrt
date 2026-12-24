#!/bin/sh

[ -n "$INCLUDE_ONLY" ] || {
. /lib/functions.sh
. /lib/functions/network.sh
. ../netifd-proto.sh
. /usr/share/libubox/jshn.sh
init_proto "$@"
}

proto_ql_mipc_init_config() {
    available=1
    no_device=1
    teardown_on_l3_link_down=1

    proto_config_add_string apn
    proto_config_add_string pincode
    proto_config_add_int auth
    proto_config_add_int mtu
    proto_config_add_string username
    proto_config_add_string password
    proto_config_add_string bearer_bitmask
    proto_config_add_string iabearer_bitmask
    proto_config_add_int roamingtype
    proto_config_add_int iptype
    proto_config_add_string iaapn
    proto_config_add_int iaiptype
    proto_config_add_int iaroamingtype
    proto_config_add_int rattype
    proto_config_add_string plmn
    proto_config_add_int vlan
    proto_config_add_int mode
    proto_config_add_int auto_conf
    proto_config_add_int retry
    proto_config_add_int ql_conf
    proto_config_add_defaults
}

pdn_lock() {
    flock -n 1022 &> /dev/null
    if [ "$?" != "0" ]; then
        exec 1022>"/var/lock/ql_mipc.lock"
        echo "check lock"
        flock 1022
        if [ "$?" != "0" ]; then
            logger "warning: procd flock for $service_name failed"
        fi
    fi
}

check_auto_apn_prov() {
    echo "Run apn provision by SIM"

    apn_data=`(mipc_wan_cli --apn_provision_by_sim)`
    [ -z "$apn_data" ] && return
    json_load "$apn_data"
    json_get_var db_apn apn
    echo "apn is $db_apn"
    [ -z "$db_apn" ] && return

    json_get_var db_auth_type auth_type
    json_get_var db_user user
    json_get_var db_password password
    json_get_var db_protocol protocol
    json_get_var db_roaming_protocol roaming_protocol
    json_get_var db_iaapn iaapn
    json_get_var db_iaprotocol iaprotocol
    json_get_var db_rattype rattype
    json_get_var db_plmn plmn

    echo "Config:$1 & SIM:$db_plmn"
    [ "$db_plmn" = $1 ] && return

    uci set network.wan.proto='ql_mipc'
    uci set network.wan.ifname="ccmni"
    uci set network.wan6.ifname="ccmni"
    uci set network.wan.apn="$db_apn"
    uci set network.wan.auth="$db_auth_type"
    uci set network.wan.username="$db_user"
    uci set network.wan.password="$db_password"
    uci set network.wan.roamingtype="$db_roaming_protocol"
    uci set network.wan.iaroamingtype="$db_roaming_protocol"
    uci set network.wan.iptype="$db_protocol"
    uci set network.wan.iaapn="$db_iaapn"
    uci set network.wan.iaiptype="$db_iaprotocol"
    uci set network.wan.rattype="$db_rattype"
    uci set network.wan.plmn="$db_plmn"
    uci commit network
    ifup wan

    echo "APN provision done for $2"
    proto_notify_error "$2" APN_CHANGE
    exit 1
}

fixup_br_ifname() {
    local section="lan"
    local eth_ifname="eth0"
    local uci_ifname

    echo "Check bridge ifname:$vlan $1 $2"
    [ $vlan -gt 0 ] && section="lan"$vlan
    has_ccmni=$(uci -q get network.$section.ifname | grep ccmni)

    [ -z "$has_ccmni" ] && return 1

    uci_ifname=$(uci -q get network.$section.ifname)
    eth_ifname=${uci_ifname// ccmni*}

    uci set network."$section".ifname="$eth_ifname"
    uci commit network

    # Bringup bridge interface if routed mode.
    if [ "$mode" -eq "1" ] ;
    then
        echo "fixup_br_ifname mode $mode"
        ifup "$section"
    fi
}

reset_nic() {
    local section="lan"

    [ $1 -gt 0 ] && section="lan"$1

    enable_vlan=$(uci -q get network.eth0.enable_vlan)
    if [ -z "$enable_vlan" ] || [ "$enable_vlan" -eq 0 ] ; then
        echo "MT7531 vlan disable, only reset port0"
        switch phy cl22 w 0 0 0x1840
        switch phy cl22 w 0 0 0x1040
    else
        echo "MT7531 vlan enable, check which port should be reset"
        i=1
        ifname=$(uci -q get network.$section.ifname | grep eth0)
        while true ;
        do
            dev=$(echo $ifname| awk '{ print $'$i' }')
            [ -z $dev ] && break
            result=$(echo $dev | grep eth0)
            if [ -z $result ] ; then
                let i++
                continue
            fi

            vlan=$(echo ${dev#*.})
            tmp=$(uci show network | grep "vlan='$vlan'" | awk -F. '{ print $2 }')
            j=1
            while true ;
            do
                port=$(uci -q get network.$tmp.ports | awk '{ print $'$j' }')
                [ -z $port ] && break
                [ "$port" == "5t" ] && break

                echo "port$port need to be reset"
                switch phy cl22 w $port 0 0x1840
                switch phy cl22 w $port 0 0x1040
                let j++
            done

            let i++
        done
    fi
}

ql_update_mtu() {
    local section="lan"
    local mtu="$1"
    local cnt=1
    local has_mtu=0

    [ $2 -gt 0 ] && section="lan"$2

    while true;
    do
        result=$(uci get dhcp."$section".dhcp_option | awk -F" " '{print $'$cnt'}')
        [ -z $result ] && break

        option=$(echo $result | awk -F, '{print $1}')
        if [ $option -eq 26 ] ; then
            value=$(echo $result | awk -F, '{print $2}')
            if [ $value -eq $mtu ] ; then
                has_mtu=1
                echo "mtu has no change!!!"
            else
                uci del_list dhcp."$section".dhcp_option="$result"
            fi

            break
        fi

        let cnt++
    done

    echo "ql_update_mtu $mtu $has_mtu"
    if [ $has_mtu -eq 0 ] ; then
        uci add_list dhcp."$section".dhcp_option="26,$mtu"
        uci commit dhcp
        /etc/init.d/dnsmasq restart >/dev/null 2>&1

        #ql_reset_nic.sh $section
        reset_nic $2
    fi
}

ql_reset_mtu() {
    local section="lan"
    local cnt=1

    [ $1 -gt 0 ] && section="lan"$1

    while true;
    do
        result=$(uci get dhcp."$section".dhcp_option | awk -F" " '{print $'$cnt'}')
        [ -z $result ] && break

        option=$(echo $result | awk -F, '{print $1}')
        if [ $option -eq 26 ] ; then
            uci del_list dhcp."$section".dhcp_option="$result"
            uci commit dhcp
            /etc/init.d/dnsmasq reload
            break
        fi

        let cnt++
    done
}

# This is a reference design by Mediatek
proto_ql_mipc_setup() {
    local interface="$1"
    local sim_state timeout retry imei

    sensitive_log=`uci get system.@system[0].enable_sensitive_log`

    echo "proto_ql_mipc_setup with $interface"

    # Meta mode handling
    bootmode=$(hexdump -v /proc/device-tree/chosen/atag,boot | awk '{print $6}')
    echo  "bootmode:${bootmode}" > /tmp/boot.txt
    if [ ${bootmode} = "0001" ] ;
    then
        proto_notify_error "$interface" META_MODE
        proto_block_restart "$interface"
        return 1
    fi

    # Modem exception handling with retry for 12 * 30 seconds
    modem_try=12
    while [ "$modem_try" -gt 0 ]
    do
        modem_status=$(cat /sys/kernel/ccci/boot | cut -c 5)
        if [ ${modem_status} -eq 5 ] ; then
            let modem_try--
            if [ "$modem_try" -eq 0 ] ; then
                proto_notify_error "$interface" MODEM_EXCEPTION
                proto_block_restart "$interface"
                return 1
            fi
            sleep 30
            echo "Modem exception retry: $modem_try times to left"
        else
            break
        fi
    done

    # Read from /etc/config/network
    json_get_vars apn auth mtu username password roamingtype iptype iaapn iaiptype iaroamingtype rattype plmn vlan mode auto_conf retry bearer_bitmask iabearer_bitmask ql_conf
    [ -z "$timeout" ] && timeout="5"
    [ -z "$retry" ] && retry="2"
    [ -z "$vlan" ] && vlan="0"
    # The IP type is IPv4v6
    [ -z "$roamingtype" ] && roamingtype="3"
    [ -z "$iaroamingtype" ] && iaroamingtype=${roamingtype}
    [ -z "$iptype" ] && iptype="3"
    # NR + LTE only
    [ -z "$rattype" ] && rattype="0"
    # Mode: 1 => Routing 2 => Bridge
    [ -z "$mode" ] && mode="1"
    [ -z "$mtu" ] && mtu="1500"
    [ -z "$auto_conf" ] && auto_conf="1"
    [ -z "$plmn" ] && plmn=""
    [ -z "$iaapn" ] && iaapn=${apn}
    [ -z "$iaiptype" ] && iaiptype=${iptype}
    [ -z "$auth" ] && auth="0"
    [ -z "$bearer_bitmask" ] && bearer_bitmask="0xfffdffff"
    [ -z "$iabearer_bitmask" ] && iabearer_bitmask=${bearer_bitmask}

    [ -z "$ql_conf" ] && ql_conf="0"

    # Setup PDN in sequence
    if [ $vlan -gt 0 ] ; then
	    echo "Wait for multiple PDN lock"
        pdn_lock
        auto_conf="0"
    fi

    # Check APN provision from SIM
    if [ "$auto_conf" = "1" ] ; then
    	check_auto_apn_prov $plmn $interface
    fi

    # UI configuration issue, no APN
    if [ -z "$apn" ] ; then
        echo "APN is empty"
        apn="0"
        iaapn="0"
    fi

    if [ ${mode} -eq 2 ] ; then
        echo "Bridge mode is enabled"
        sysctl -w net.ipv6.conf.default.accept_ra=0
        echo 1 > /proc/ccmni/bridge_mode_control
    fi

    # Check CFUN State
    cfun_retry=5
    while [ "$cfun_retry" -gt 0 ]
    do
        cfun_state=$(mipc_wan_cli --nw_radio_state_get 0)

        if [ "$cfun_state" != "Get SW radio state:MIPC_NW_RADIO_STATE_ON" ] ; then
            echo "radio state get failed or state is off"
            let cfun_retry--
            if [ "$cfun_retry" -eq 0 ] ; then
                proto_notify_error "$interface" CFUN_IS_OFF
                proto_block_restart "$interface"
                return 1
            fi
            sleep 3
        else
            break
        fi
    done

    echo "Radio on ia:[${iaapn} ${rattype} ${iaiptype} ${iaroamingtype}]"
    mipc_wan_cli --check_ia ${iaapn} ${rattype} ${iaiptype} ${iaroamingtype} "${username}" "${password}" ${auth} ${iabearer_bitmask}

    imei=$(cat /tmp/imei) >/dev/null 2>&1
    [ -z "$imei" ] && imei=$(mipc_wan_cli --get_imei)
    if [ -z "$imei" ] ; then
        echo "no imei & stop to setup data call"
        proto_notify_error "$interface" NO_IMEI
        proto_block_restart "$interface"
        return 1
    fi
    echo "$imei" > /tmp/imei

    net_srv=$(ubus call service list | grep mtk_netagent)
    if [ -z "$net_srv" ] ; then
       echo "Wait for mtk_netagnet service ready"
       sleep 1
       return 1
    fi

    check_sim_count=0
    sim_status=$(mipc_wan_cli --show_sim_status)
    while [ "$sim_status" != "MIPC_SIM_STATUS_COMPLETE_READY" ]
    do
        if [ ${sim_status} == "MIPC_SIM_STATUS_SIM_PIN" ]; then
            echo "SIM PIN is enabled"
            proto_notify_error "$interface" SIM_PIN_LOCKED
            proto_block_restart "$interface"
            return 1
        elif [ ${sim_status} == "MIPC_SIM_STATUS_SIM_PUK" ]; then
            echo "SIM PUK is enabled"
            proto_notify_error "$interface" SIM_PUK_LOCKED
            proto_block_restart "$interface"
            return 1
        elif [ ${sim_status} == "MIPC_SIM_STATUS_NOT_INSERT" ]; then
            echo "SIM is not inserted"
        fi

        if [ "$check_sim_count" -lt "$timeout" ]; then
            let check_sim_count++
            echo "$sim_status with $check_sim_count"
            sleep 2;
        else
            echo "SIM not initialized"
            proto_notify_error "$interface" SIM_NOT_INITIALIZED
            proto_block_restart "$interface"
            return 1
        fi
        sim_status=$(mipc_wan_cli --show_sim_status)
    done

    # Wait network registartion status
    echo "Check Network status"
    nw_status=$(mipc_wan_cli --check_nw_status)

    if [ $vlan -eq 0 ] ; then
        # Deactivate data call firstly by APN
        mipc_wan_cli --data_call_deact_apn "$apn"
    fi

    echo "starting connection with apn '${apn}' in '${nw_status}' mtu:${mtu}"
    json_init
    json_add_string "apn" "$apn"
    json_add_int    "ip_type" "$iptype"
    json_add_int    "roaming_type" "$roamingtype"
    json_add_int    "auth_type" "$auth"
    json_add_string "username" "$username"
    json_add_string "password" "$password"
    json_add_string "bearer_bitmask" "$bearer_bitmask"
    json_add_int "mtu" "$mtu"
    json_add_int "mode" "$mode"
    cmd_args=`json_dump`

    while [ "$retry" -gt 0 ]
    do
        data_call_result=`(mipc_wan_cli --data_call_act "${cmd_args}")`
        json_load "$data_call_result"
        json_get_var result result
        echo "data call result:${result}"
        if [ $result -eq 0 ] ; then
            echo "Connect OK"
            break;
        else
            sleep 3
            mipc_wan_cli --check_ia ${iaapn} ${rattype} ${iaiptype} ${iaroamingtype} "${username}" "${password}" ${auth} ${iabearer_bitmask}
            nw_status=$(mipc_wan_cli --check_nw_status)

            let retry--
            if [ "$retry" -eq 0 ] ; then
                echo "Unable to connect"
                proto_notify_error "$interface" CONNECT_FAILED_RETRY_LATER
                proto_block_restart "$interface"
                return 1
            fi
            echo "Data call retry: $retry times to left"
        fi
    done

    json_get_var cid cid
    json_get_var ifname ifname
    json_get_var v4_addr v4_addr
    json_get_var v4_mask v4_mask
    json_get_var v4_gw   v4_gw
    json_get_var odu_addr   odu_addr
    json_get_var odu_dhcp_offset   odu_dhcp_offset
    json_get_var v4_dns1 v4_dns1
    json_get_var v4_dns2 v4_dns2
    json_get_var v4_mtu v4_mtu

    json_get_var v6_addr v6_addr
    json_get_var v6_prefix v6_prefix
    json_get_var v6_gw v6_gw
    json_get_var v6_dns1 v6_dns1
    json_get_var v6_dns2 v6_dns2
    json_get_var v6_mtu v6_mtu
    json_get_var clatd clatd

    json_get_var nw_apn nw_apn
    json_get_var qci qci
    json_get_var dl_ambr dl_ambr
    json_get_var ul_ambr ul_ambr

    # Check ifname is up before notify OpenWRT
    # Because of PDN may be activated & deactivated soon by modem during IPv6 global address checking
    if_check=$(ip link show $ifname up)
    if [ -z "$if_check" ] ; then
        echo "$ifname is down & re-connect"
        echo `ip link show $ifname`
        return 1
    fi

    # Correct bridge ifname if it has ccmni interface
    fixup_br_ifname $vlan $mode

    # ULA workaround: set dhcp.lan.ra_default=1 to force annoucing default route
    if [ ${v6_addr:0:2} == "fc" ] || [ ${v6_addr:0:2} == "fd" ] ; then
        uci set dhcp.lan.ra_default=1
        uci commit dhcp
    fi

    if [ ${mode} -eq "2" ] ; then
        proto_init_update "$ifname" 1 1
        proto_set_keep 1

        proto_add_data
        json_add_string "cid" "$cid"
        json_add_string "mode" "$mode"
        json_add_string "clatd" "$clatd"
        json_add_string "vlan" "$vlan"
        json_add_string "nw_apn" "$nw_apn"
        json_add_string "qci" "$qci"
        json_add_string "dl_ambr" "$dl_ambr"
        json_add_string "ul_ambr" "$ul_ambr"
        proto_close_data
        proto_send_update "$interface"

        [ $vlan -gt 0 ] && flock -u 1022
        ql_mipc_setup_bridge "$ifname" "$v4_addr" "$v4_mask" "$v4_gw" "$v4_dns1" "$v4_dns2" "$v4_mtu" "$v6_addr" "$v6_dns1" "$v6_dns2" "$odu_addr" "$odu_dhcp_offset" "$vlan"
    else
        echo "Setting up $ifname & update connection info."
        proto_init_update "$ifname" 1
        proto_set_keep 1

        if [ -n "$v4_addr" ] ; then
           proto_add_ipv4_address "${v4_addr}" "${v4_mask}"
        fi
        if [ -n "$v4_gw" ] ; then
            [ $sensitive_log == '1' ] && echo "adding default IPv4 route via ${v4_gw}"
            if [ ${mode} -ne 2 ] ; then
                proto_add_ipv4_route "0.0.0.0" "0" "${v4_gw}" "${v4_addr}"
            fi
        fi
        if [ -n "$v4_dns1" ] ; then
            proto_add_dns_server "${v4_dns1}"
        fi
        if [ -n "$v4_dns2" ] ; then
            proto_add_dns_server "${v4_dns2}"
        fi

        if [ -n "$v6_addr" ] ; then
            proto_add_ipv6_address "${v6_addr}" "128"
        fi
        if [ -n "$v6_prefix" ] ; then
            proto_add_ipv6_prefix "${v6_addr:0:20}:/${v6_prefix}"
        fi
        if [ -n "$v6_gw" ] ; then
            proto_add_ipv6_route "::0" 0 "$v6_gw"
        fi
        if [ -n "$v6_dns1" ] ; then
            proto_add_dns_server "${v6_dns1}"
        fi
        if [ -n "$v6_dns2" ] ; then
            proto_add_dns_server "${v6_dns2}"
        fi

        # Enable MTU clamping for PDN for both directions
        uci set firewall.@zone[0].mtu_fix='1'
        uci set firewall.@zone[1].mtu_fix='1'
        uci commit firewall

        if [ -n "$clatd" ] ; then
            clad_if=`uci get network.clatd`
            if [ -z $clad_if ] ; then
                echo "Setup clatd interface"
                uci set network.clatd=interface
                uci set network.clatd.proto='464xlat'
                # Disable ip6prefix setting & perform DNS query with ipv4only.arpa
                # to confirm operator supports clatd function
                # uci set network.clatd.ip6prefix='64:ff9b::/96'
                uci set network.clatd.tunlink='wan'
                uci commit network

                uci set firewall.@zone[1].network='wan wan6 clatd'
                uci set firewall.@zone[1].forward='ACCEPT'
                uci commit firewall
            fi
            ifup clatd
        fi

        proto_add_data
        json_add_string "cid" "$cid"
        json_add_string "mode" "$mode"
        json_add_string "clatd" "$clatd"
        json_add_string "vlan" "$vlan"
        json_add_string "nw_apn" "$nw_apn"
        json_add_string "qci" "$qci"
        json_add_string "dl_ambr" "$dl_ambr"
        json_add_string "ul_ambr" "$ul_ambr"
        proto_close_data
        proto_send_update "$interface"

        ql_update_mtu "$v4_mtu" "$vlan"

        if [ $vlan -eq 0 ] || [ $ql_conf -eq 0 ] ; then
            return 0
        fi

        if [ -n "$v4_addr" ] ; then
            # set route
            ip route add default dev $ifname table $vlan
            ipaddr=$(uci -q get network."lan$vlan".ipaddr)
            ipaddr=${ipaddr%.*}.0/24
            ip route add $ipaddr dev br-lan$vlan table $vlan

            # set rule
            iptables -D PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w
            iptables -I PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w
            ip rule del fwmark 30$vlan table $vlan
            ip rule add fwmark 30$vlan table $vlan
        fi

        if [ -n "$v6_addr" ] ; then
            ip6addr=${v6_addr:0:20}:1/64
            ip -6 addr add $ip6addr dev br-lan$vlan

            # set route
            ip -6 route add default dev $ifname table $vlan
            ip -6 route add $ip6addr dev br-lan$vlan table $vlan

            # set rule
            ip6tables -D PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w
            ip6tables -I PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w
            ip -6 rule del fwmark 30$vlan table $vlan
            ip -6 rule add fwmark 30$vlan table $vlan
        fi
    fi

    return 0
}

proto_ql_mipc_teardown() {

    echo "[MIPC] Stopping network $interface"

    json_load "$(ubus call network.interface.$interface status)"
    json_select data
    json_get_vars mode
    json_get_vars cid
    json_get_vars clatd
    json_get_vars vlan

    # Stop PDN in sequence
    if [ $vlan -gt 0 ] ; then
        echo "Wait for multiple PDN lock"
        pdn_lock
    fi

    # Remove all pending commands firstly
    #killall mipc_wan_cli >/dev/null 2>&1

    if [ -n "$cid" ] ; then
        echo "Deactivate data call with cid=""$cid"
        mipc_wan_cli --data_call_deact "${cid}"

        # Avoid pending command for data_call_deact
        pid=$(ps | grep "mipc_wan_cli --data_call_deact ${cid}" | awk '{ print $1}' | head -1)
        kill -9 $pid
    fi

    [ $vlan -gt 0 ] && flock -u 1022

    proto_init_update "*" 0
    proto_send_update "$interface"
    proto_notify_error "$interface" STOPPED

    uci_mode="$(uci -q get network.$interface.mode)"
    [ -z "$uci_mode" ] && uci_mode="1"
    [ -z "$mode" ] && mode="$(uci -q get network.$interface.mode)"
    # Mode: 1 => Routing 2 => Bridge
    [ -z "$mode" ] && mode="1"

    if [ ${mode} -ne ${uci_mode} ] ; then
        echo "change mode before, lan should be reset"
        [ -z "$vlan" ] && return
        ql_mipc_reset_bridge "$vlan"
    elif [ ${mode} -eq 1 ] && [ ${uci_mode} -eq 1 ] ; then
        echo "route mode, wan down"
        [ -z "$vlan" ] && return
        ql_reset_mtu "$vlan"
    elif [ ${mode} -eq 2 ] && [ ${uci_mode} -eq 2 ] ; then
        echo "bridge mode, wan down"
        [ -z "$vlan" ] && return
        ql_mipc_reset_bridge "$vlan"
    fi
}

ql_mipc_reset_bridge() {
    local section="lan"
    local eth_ifname="eth0"
    local uci_ifname

    # For single PDN case
    [ -z "$1" ] && vlan="0"

    [ $vlan -gt 0 ] && section="lan"$vlan
    #[ $vlan -gt 0 ] && eth_ifname="eth0."$vlan"0"

    uci_ifname=$(uci -q get network.$section.ifname)
    eth_ifname=${uci_ifname// ccmni*}

    echo "Clear bridge $eth_ifname for $section"

    sysctl -w net.ipv6.conf.default.router_solicitations=-1
    sysctl -w net.ipv6.conf.default.accept_ra=0

    if [ $vlan -eq 0 ] ; then
        uci set network."$section".ipaddr="192.168.1.1"
    else
        uci set network."$section".ipaddr="192.168."$vlan".1"
    fi

    uci set network."$section".ifname="$eth_ifname"
    uci set network."$section".netmask="255.255.255.0"
    uci set network."$section".ip6assign=60
    uci -q delete network."$section".gateway
    uci -q delete network."$section".dns
    uci -q delete network."$section".ip6addr
    uci -q delete network."$section".macaddr
    uci commit network

    # Wait for br-lan ready to use
    uci set dhcp."$section".start=150
    uci set dhcp."$section".limit=100
    uci set dhcp."$section".leasetime=12h
    uci -q delete dhcp."$section".dhcp_option
    uci -q delete dhcp."$section".dns
    uci commit dhcp

    if [ $vlan -gt 0 ] ; then
        /etc/init.d/dnsmasq stop "$section"_dnsmasq
    else
        /etc/init.d/dnsmasq stop
        echo > "/tmp/dhcp.leases"
    fi

    ifdown "$section"
    sleep 3
    ifup "$section"

    if [ $vlan -gt 0 ] ; then
        /etc/init.d/dnsmasq start "$section"_dnsmasq
    else
        /etc/init.d/dnsmasq start
    fi

    reset_nic $vlan

    # add wifi to br-lan
    if [ "$vlan" -eq 0 ]; then
        for wifi in $(iwpriv | grep Available | grep -Eo '^[a-zA-Z0-9]+');
        do
            if [ $(ifconfig | grep -c $wifi ) == 1 ] ; then
                brctl addif br-lan $wifi
            fi
        done
    fi

    echo "clean bridge is done"
}

ql_mipc_setup_bridge() {
    local ifname="$1"
    local v4_addr="$2"
    local v4_prefix="$3"
    local v4_gw="$4"
    local v4_dns1="$5"
    local v4_dns2="$6"
    local v4_mtu="$7"
    local v6_addr="$8"
    local v6_dns1="$9"
    local v6_dns2="$10"
    local odu_addr="$11"
    local odu_dhcp_offset="$12"
    local section="lan"
    local eth_ifname="eth0"
    local uci_ifname

    [ $13 -gt 0 ] && section="lan"$13
    [ $13 -gt 0 ] && eth_ifname="eth0."$13"0"

    uci_ifname=$(uci -q get network.$section.ifname)
    if [ -n "$uci_ifname" ] ; then
        eth_ifname=$uci_ifname
    fi

    echo "Update v4 bridge with $eth_ifname for $section"
    # eth interface firstly
    uci_ifname="$eth_ifname $ifname"

    macaddr="$(cat /sys/class/net/$ifname/address)" 2>/dev/null
    uci set network."$section".macaddr="$macaddr"
    uci set network."$section".ifname="$uci_ifname"
    uci -q delete network."$section".ip6assign

    uci -q delete dhcp."$section".dhcp_option
    uci -q delete dhcp."$section".dns
    #uci set dhcp."$section".leasetime="1m"

    if [ "$v4_addr" != "" ] ; then
        local v4_netmask
        eval "$(ipcalc.sh "$v4_addr/$v4_prefix")";v4_netmask=$NETMASK

        # workaround
        if [ $odu_dhcp_offset -eq 0 ] ; then
            echo "special addr:$v4_addr"

            v4_netmask="255.0.0.0"

            v4_addr2=$(echo "$v4_addr" | awk -F. '{print $2}')
            v4_addr3=$(echo "$v4_addr" | awk -F. '{print $3}')
            let odu_dhcp_offset=65536*v4_addr2+256*v4_addr3

            odu_addr=${v4_addr%.*}.2
            v4_gw=${v4_addr%.*}.1
        elif [ $odu_dhcp_offset -eq 255 ] ; then
            echo "special addr:$v4_addr"

            v4_netmask="255.255.0.0"
            segment=$(echo "$v4_addr" | awk -F. '{print $3}')
            let odu_dhcp_offset=segment*256+255
        else
            echo "No special treatment is required"
        fi

        echo "new ip:$odu_addr"
        uci set network."$section".ipaddr="$odu_addr"
        uci set network."$section".netmask="$v4_netmask"
        uci set network."$section".gateway="$v4_gw"
        uci set network."$section".dns="$v4_dns1"

        uci set dhcp."$section".start="$odu_dhcp_offset"
        uci set dhcp."$section".limit=1
        uci add_list dhcp."$section".dhcp_option="1,$v4_netmask"
        uci add_list dhcp."$section".dhcp_option="3,$v4_gw"
        uci add_list dhcp."$section".dhcp_option="6,$v4_dns1"
        uci add_list dhcp."$section".dhcp_option="26,$v4_mtu"
    fi

    if [ "$v6_addr" != "" ] ; then
        sysctl -w net.ipv6.conf.default.router_solicitations=3
        sysctl -w net.ipv6.conf.default.accept_ra=2
        uci set network."$section".ip6addr="$v6_addr"

        if [ -n "$v6_dns1" ] ; then
            uci add_list dhcp."$section".dns="$v6_dns1"
        fi
        if [ -n "$v6_dns2" ] ; then
            uci add_list dhcp."$section".dns="$v6_dns2"
        fi
    else
        sysctl -w net.ipv6.conf.default.router_solicitations=-1
        sysctl -w net.ipv6.conf.default.accept_ra=0
    fi
    uci commit network
    uci commit dhcp

    # stop service
    if [ $13 -gt 0 ] ; then
        /etc/init.d/dnsmasq stop "$section"_dnsmasq
    else
        /etc/init.d/dnsmasq stop
        echo > "/tmp/dhcp.leases"
    fi

    #ql_reset_nic.sh $section
    ifdown "$section"
    sleep 3
    ifup "$section"
    ip addr flush dev $ifname
    brctl addif br-$section $ifname

    # start service
    if [ $13 -gt 0 ] ; then
        /etc/init.d/dnsmasq start "$section"_dnsmasq
    else
        /etc/init.d/dnsmasq start
    fi

    reset_nic $13

    # add wifi to br-lan
    if [ "${13}" -eq 0 ]; then
        for wifi in $(iwpriv | grep Available | grep -Eo '^[a-zA-Z0-9]+');
        do
            if [ $(ifconfig | grep -c $wifi ) == 1 ] ; then
                brctl addif br-lan $wifi
            fi
        done
    fi
}

[ -n "$INCLUDE_ONLY" ] || {
    add_protocol ql_mipc
}
