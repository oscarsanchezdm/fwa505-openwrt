#!/bin/sh

. /usr/share/libubox/jshn.sh

set_firewall()
{
    local vlan="$1"

    echo "set firewall for vlan$vlan"
    uci del_list firewall.@zone[0].network=lan$vlan
    uci add_list firewall.@zone[0].network=lan$vlan
    uci del_list firewall.@zone[1].network=wan$vlan
    uci add_list firewall.@zone[1].network=wan$vlan
    uci commit firewall
}

set_wan()
{
    local vlan="$1"
    local mode="$2"
    local apn="$3"
    local iaapn="$4"
    local iptype="$5"

    echo "set wan$vlan"

    if [ $vlan -eq 1 ] ; then
        uci rename network.wan=wan1 >/dev/null 2>&1
    fi

    uci set network.wan$vlan=interface
    uci set network.wan$vlan.proto=ql_mipc
    uci set network.wan$vlan.ifname=ccmni
    uci set network.wan$vlan.apn=$apn
    uci set network.wan$vlan.iaapn=$iaapn
    uci set network.wan$vlan.iptype=$iptype
    uci set network.wan$vlan.vlan=$vlan
    uci set network.wan$vlan.mode=$mode
    uci set network.wan$vlan.retry=5
    uci set network.wan$vlan.ql_conf=1
    uci commit network
    ifup wan$vlan
    sleep 3
}

set_dhcp()
{
    local vlan="$1"

    echo "set dhcp$vlan"

    if [ $vlan -eq 1 ] ; then
        uci rename dhcp.lan=lan1 >/dev/null 2>&1
        uci rename dhcp.@dnsmasq[0]=lan1_dnsmasq >/dev/null 2>&1
    fi

    # add dnsmasq
    section=lan"$vlan"_dnsmasq
    uci set dhcp.$section=dnsmasq
    uci set dhcp.$section.rebind_localhost='1'
    uci set dhcp.$section.local='/lan'$vlan'/'
    uci set dhcp.$section.domain='lan'$vlan''
    uci set dhcp.$section.readethers='1'
    uci set dhcp.$section.leasefile='/tmp/dhcp.leases.lan'$vlan''
    uci set dhcp.$section.resolvfile='/tmp/resolv.conf.auto'

    uci set dhcp.lan$vlan=dhcp
    uci set dhcp.lan$vlan.interface=lan$vlan
    uci set dhcp.lan$vlan.leasetime=12h
    uci set dhcp.lan$vlan.dhcpv6=server
    uci set dhcp.lan$vlan.ra=server
    uci set dhcp.lan$vlan.start=150
    uci set dhcp.lan$vlan.limit=100
    uci set dhcp.lan$vlan.instance=$section
    uci commit dhcp
}

set_lan()
{
    local vlan="$1"
    local ipv4_addr="$2"
    local netmask="$3"
    local ifname=""
    local bridge_empty=1

    echo "set lan$vlan"

    if [ $vlan -eq 1 ] ; then
        uci rename network.lan=lan1 >/dev/null 2>&1
    fi

    if [ $# -ge 4 ] ; then
        for i in `seq 4 1 $#`
        do
            if [ "$(eval echo "$"$i)" = ra0 ] || [ "$(eval echo "$"$i)" = rai0 ] ; then
                continue
            fi

            ifname="$ifname $(eval echo "$"$i)"
            bridge_empty=0
        done
    fi

    uci set network.lan$vlan=interface
    uci set network.lan$vlan.ifname="$ifname"
    uci set network.lan$vlan.type=bridge
    uci set network.lan$vlan.proto=static
    uci set network.lan$vlan.ipaddr=$ipv4_addr
    uci set network.lan$vlan.netmask=$netmask
    uci set network.lan$vlan.ip6assign=60
    uci set network.lan$vlan.bridge_empty=$bridge_empty
    uci commit network
    ifup lan$vlan

    # Make sure the bridge is established
    sleep 1

    if [ $# -ge 4 ] ; then
        for i in `seq 4 1 $#`
        do
            if [ $(eval echo "$"$i) != "ra0" ] && [ $(eval echo "$"$i) != "rai0" ] ; then
                continue
            fi

            brctl addif br-lan$vlan $(eval echo "$"$i)
        done
    fi

    # set route
    ipaddr=${ipv4_addr%.*}.0/24
    ip route add $ipaddr dev br-lan$vlan table $vlan

    # set rule
    iptables -D PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w >/dev/null 2>&1
    iptables -I PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w >/dev/null
    ip rule del fwmark 30$vlan table $vlan >/dev/null 2>&1
    ip rule add fwmark 30$vlan table $vlan >/dev/null
}

reset_configuration()
{
    for vlan in `seq 1 1 8`
    do
        uci del network.wan$vlan >/dev/null 2>&1
        uci del network.lan$vlan >/dev/null 2>&1
        uci del dhcp.lan"$vlan"_dnsmasq >/dev/null 2>&1
        uci del dhcp.lan$vlan >/dev/null 2>&1

        uci del_list firewall.@zone[0].network="lan$vlan" >/dev/null 2>&1
        uci del_list firewall.@zone[1].network="wan$vlan" >/dev/null 2>&1
        iptables -D PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w >/dev/null 2>&1
        ip rule del fwmark 30$vlan table $vlan >/dev/null 2>&1
        ip6tables -D PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w >/dev/null 2>&1
        ip -6 rule del fwmark 30$vlan table $vlan >/dev/null 2>&1
    done

    uci commit
}

check_stopped()
{
    flag=0
    while [ $flag -eq 0 ]
    do
        for i in `seq 0 1 8`
        do
            not_found=0
            if [ "$i" -eq 0 ] ; then
                ubus call network.interface.wan status >/dev/null 2>&1
            else
                ubus call network.interface.wan$vlan status >/dev/null 2>&1
            fi

            if [ "$?" != "0" ]; then
                not_found=1
            else
                has_stopped="$(echo "$(ifstatus wan | grep errors)" | awk -v param=errors '{ printf( "%d\n", match( $0, param ) ) }')"
            fi

            if [ "$has_stopped" = 0 ] && [ $not_found -eq 0 ] ; then
                flag=0
                sleep 1
                break
            else
                flag=1
            fi
        done
    done
}

set_default_for_auto_datacall()
{
    echo "-----------------------------------------"
    read -p "please input the num of PDN (valid: 2-8): " num
    if [ $num -lt 2 ] || [ $num -gt 8 ] ; then
        echo "invalid param"
        exit;
    fi

    echo "please choose the mode: "
    echo "1) route"
    echo "2) ip passthrough"
    read mode

    # ifdown interface
    ifdown -a

    # make sure that all wans have been down
    check_stopped

    # reset
    reset_configuration

    # set lan
    for i in `seq 1 1 $num`
    do
        set_lan "$i" "192.168.$i.1" "255.255.255.0" "eth0.$i"
    done

    # set dhcp
    for i in `seq 1 1 $num`
    do
        set_dhcp "$i"
    done

    /etc/init.d/dnsmasq stop >/dev/null 2>&1
    # setup dnsmasq
    for i in `seq 1 1 $num`
    do
        /etc/init.d/dnsmasq start lan"$i"_dnsmasq
    done

    /etc/init.d/odhcpd restart >/dev/null 2>&1

    # set firewall
    for i in `seq 1 1 $num`
    do
        set_firewall "$i"
    done
    /etc/init.d/firewall reload >/dev/null 2>&1

    # get iaapn
    json_load "$(mipc_wan_cli --apn_provision_by_sim)"
    json_get_var iaapn apn

    [ -z "$iaapn" ] && iaapn="default"

    echo "iaapn=$iaapn"

    # set wan1
    set_wan "1" "$mode" "$iaapn" "$iaapn" "3"

    # set wan2
    set_wan "2" "$mode" "internet" "$iaapn" "3"

    if [ $num -ge 3 ] ; then
        # set others
        for i in `seq 3 1 $num`
        do
            set_wan "$i" "$mode" "test$i" "$iaapn" "3"
        done
    fi

    ifup loopback
}

set_wan_by_manual()
{
    local choice
    local exit_flag=0
    local delete=0

    read -p "please input the vlan id: " vlan
    if [ $vlan -le 0 ] || [ -z $vlan ] ; then
        exit 1
    fi

    # get iaapn
    json_load "$(mipc_wan_cli --apn_provision_by_sim)"
    json_get_var iaapn apn

    [ -z "$iaapn" ] && iaapn="default"

    echo "iaapn=$iaapn"

    # apn
    uci_apn=$(uci get network.wan$vlan.apn) >/dev/null 2>&1
    if [ "$?" != "0" ]; then
        if [ $vlan -eq 1 ] ; then
            uci_apn=$iaapn
        elif [ $vlan -eq 2 ] ; then
            uci_apn="internet"
        else
            uci_apn="test$vlan"
        fi
    fi
    apn=$uci_apn

    # iaapn
    uci_iaapn=$(uci get network.wan$vlan.iaapn) >/dev/null 2>&1
    if [ "$?" != "0" ]; then
        uci_iaapn=$iaapn
    fi
    iaapn=$uci_iaapn

    # mode
    uci_mode=$(uci get network.wan$vlan.mode) >/dev/null 2>&1
    if [ "$?" != "0" ]; then
        uci_mode=1
    fi
    mode=$uci_mode

    # iptype
    uci_iptype=$(uci get network.wan$vlan.iptype) >/dev/null 2>&1
    if [ "$?" != "0" ]; then
        uci_iptype=3
    fi
    iptype=$uci_iptype


    while [ $exit_flag -eq 0 ]
    do
        echo "If there is no special requirement, you can exit directly"
        echo "0) set mode"
        echo "1) set apn"
        echo "2) set iaapn"
        echo "3) set iptype"
        echo "4) delete"
        echo "5) exit"
        read choice
        case $choice in
            0)
                read -p "please input the mode (1:route 2:ip passthrough others:default): " mode
                if [ -z "$mode" ] ; then
                    mode=$uci_mode
                fi
                ;;
            1)
                read -p "please input the apn (enter by default): " apn
                if [ -z "$apn" ] ; then
                    apn=$uci_apn
                fi
                ;;
            2)
                read -p "please input the iaapn (enter by default): " iaapn
                if [ -z "$iaapn" ] ; then
                    iaapn=$uci_iaapn
                fi
                ;;
            3)
                read -p "please input the iptype (1:IPv4 2:IPv6 3:IPv4v6 others:default): " iptype
                if [ -z "$iptype" ] ; then
                    iptype=$uci_iptype
                fi
                ;;
            4)
                delete=1
                exit_flag=1
                ;;
            *)
                exit_flag=1
                ;;
        esac
    done

    uci del_list firewall.@zone[1].network=wan$vlan

    if [ $delete -eq 1 ] ; then
        ifdown wan$vlan
        uci del network.wan$vlan >/dev/null 2>&1
        uci commit network
    else
        set_wan $vlan $mode $apn $iaapn $iptype
        uci add_list firewall.@zone[1].network=wan$vlan
    fi

    uci commit firewall
    /etc/init.d/firewall reload >/dev/null 2>&1
}

set_lan_by_manual()
{
    local choice
    local exit_flag=0
    local delete=0

    read -p "please input the vlan id: " vlan
    if [ $vlan -le 0 ] || [ -z $vlan ] ; then
        exit 1
    fi

    # ipv4 ipaddr
    uci_ipaddr=$(uci get network.lan$vlan.ipaddr) >/dev/null 2>&1
    if [ "$?" != "0" ]; then
        uci_ipaddr="192.168.$vlan.1"
    fi
    ipv4_addr=$uci_ipaddr

    # netmask
    uci_netmask=$(uci get network.lan$vlan.netmask) >/dev/null 2>&1
    if [ "$?" != "0" ]; then
        uci_netmask="255.255.255.0"
    fi
    netmask=$uci_netmask

    # ifname
    uci_ifname=$(uci get network.lan$vlan.ifname) >/dev/null 2>&1
    if [ "$?" != "0" ]; then
        uci_ifname="eth0.$vlan"
    fi
    ifname=$uci_ifname

    while [ $exit_flag -eq 0 ]
    do
        echo "If there is no special requirement, you can exit directly"
        echo "0) set IPv4 addr"
        echo "1) set netmask"
        echo "2) set ifname"
        echo "3) delete"
        echo "4) exit"
        read choice
        case $choice in
            0)
                read -p "please input the ipv4 addr (enter by default): " ipv4_addr
                if [ -z "$ipv4_addr" ] ; then
                    ipv4_addr=$uci_ipaddr
                fi
                ;;
            1)
                read -p "please input the netmask (enter by default): " netmask
                if [ -z "$netmask" ] ; then
                    netmask=$uci_netmask
                fi
                ;;
            2)
                read -p "please input the ifname (member of bridge, enter by default): " ifname
                if [ -z "$ifname" ] ; then
                    ifname=$uci_ifname
                else
                    start="$(echo "$uci_ifname" | awk -v param=ccmni '{ printf( "%d\n", match( $0, param ) ) }')"
                    if [ "$start" != 0 ] ; then
                        ccmni=${uci_ifname:$start-1:7}
                        ifname="$ifname $ccmni"
                    fi
                fi
                ;;
            3)
                delete=1
                exit_flag=1
                ;;
            *)
                exit_flag=1
                ;;
        esac
    done

    uci del_list firewall.@zone[0].network=lan$vlan >/dev/null 2>&1

    if [ $delete -eq 1 ] ; then
        ifdown lan$vlan
        uci del network.lan$vlan >/dev/null 2>&1
        uci del dhcp.lan$vlan >/dev/null 2>&1
        uci commit
        /etc/init.d/dnsmasq reload >/dev/null 2>&1
    else
        set_lan $vlan $ipv4_addr $netmask $ifname

        ubus call network.interface.wan$vlan status >/dev/null 2>&1
        if [ "$?" = "0" ]; then
            json_load "$(ubus call network.interface.wan$vlan status)"
            json_select ipv6-prefix
            json_select 1
            json_get_vars address
            if [ -n "$address" ] ; then
                ip -6 addr add "$address"1/64 dev br-lan$vlan
                ip -6 route add "$address"1/64 dev br-lan$vlan table $vlan
                ip6tables -D PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w
                ip6tables -I PREROUTING -t mangle -i br-lan$vlan -j MARK --set-mark 30$vlan -w
                ip -6 rule del fwmark 30$vlan table $vlan
                ip -6 rule add fwmark 30$vlan table $vlan
            fi
        fi

        uci add_list firewall.@zone[0].network=lan$vlan

        uci show dhcp.lan$vlan >/dev/null 2>&1
        if [ "$?" != "0" ]; then
            set_dhcp $vlan
            /etc/init.d/dnsmasq reload >/dev/null 2>&1
        fi
    fi

    uci commit firewall
    /etc/init.d/firewall reload >/dev/null 2>&1
}

reset()
{
    echo "Please wait patiently......."

    ifdown -a

    # make sure that all wans have been down
    check_stopped

    /etc/init.d/dnsmasq stop >/dev/null 2>&1

    # reset
    reset_configuration

    /etc/init.d/firewall reload >/dev/null 2>&1

    uci set network.wan=interface
    uci set network.wan.ifname=ccmni
    uci set network.wan.proto=ql_mipc

    uci set network.lan=interface
    uci set network.lan.ifname="eth0 eth1"
    uci set network.lan.type=bridge
    uci set network.lan.proto=static
    uci set network.lan.ipaddr=192.168.1.1
    uci set network.lan.netmask=255.255.255.0
    uci set network.lan.ip6assign=60
    uci commit network

    ifup wan
    ifup lan
    ifup loopback
    sleep 1

    uci add dhcp dnsmasq
    uci set dhcp.@dnsmasq[-1].domainneeded='1'
    uci set dhcp.@dnsmasq[-1].boguspriv='1'
    uci set dhcp.@dnsmasq[-1].filterwin2k='0'
    uci set dhcp.@dnsmasq[-1].localise_queries='1'
    uci set dhcp.@dnsmasq[-1].rebind_protection='1'
    uci set dhcp.@dnsmasq[-1].rebind_localhost='1'
    uci set dhcp.@dnsmasq[-1].local='/lan/'
    uci set dhcp.@dnsmasq[-1].domain='lan'
    uci set dhcp.@dnsmasq[-1].expandhosts='1'
    uci set dhcp.@dnsmasq[-1].nonegcache='0'
    uci set dhcp.@dnsmasq[-1].authoritative='1'
    uci set dhcp.@dnsmasq[-1].readethers='1'
    uci set dhcp.@dnsmasq[-1].leasefile='/tmp/dhcp.leases'
    uci set dhcp.@dnsmasq[-1].resolvfile='/tmp/resolv.conf.auto'
    uci set dhcp.@dnsmasq[-1].nonwildcard='1'
    uci set dhcp.@dnsmasq[-1].localservice='1'

    uci set dhcp.lan=dhcp
    uci set dhcp.lan.interface=lan
    uci set dhcp.lan.leasetime=12h
    uci set dhcp.lan.dhcpv6=server
    uci set dhcp.lan.ra=server
    uci set dhcp.lan.start=150
    uci set dhcp.lan.limit=100

    uci commit dhcp
    /etc/init.d/dnsmasq start >/dev/null 2>&1
    /etc/init.d/odhcpd reload >/dev/null 2>&1

    brctl addif br-lan rai0
    brctl addif br-lan ra0
}

echo "please choose the configuration: "
echo "0) all by default"
echo "1) wan"
echo "2) lan"
echo "3) reset"
read conf
echo "-----------------------------------------"

case $conf in
    0)
        set_default_for_auto_datacall
        ;;
    1)
        set_wan_by_manual
        ;;
    2)
        set_lan_by_manual
        ;;
    3)
        reset
        ;;
    *)
        echo "commond error"
        ;;
esac