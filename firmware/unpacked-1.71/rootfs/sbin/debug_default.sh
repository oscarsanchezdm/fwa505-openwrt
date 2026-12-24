#!/bin/sh
## Defailt version: 
##   Similar as tiny version. 
##   Only keep most commom opal / openwrt platform command

if [ -n "${DBG_DEFAULT_SH_INCLUDED}" ]; then
  return
fi
DBG_DEFAULT_SH_INCLUDED=1

dumplog () {

echo "System Information (Default ver)" >> $DebugFile

echo "*******************************************" >> $DebugFile
cat /etc/banner | grep Version >> $DebugFile
cat /etc/banner | grep Build >> $DebugFile
echo "    Verinfo: "`cat /proc/version` >> $DebugFile
echo " SystemDate: "`date -R` >> $DebugFile
echo "     Uptime: "`uptime | sed -r 's/(.*)(up)(.*)/\3/g'` >> $DebugFile
echo "===========================================" >> $DebugFile

sys atsh >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nDaemon Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
ps -wl >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nInterface Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
ifconfig >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nARP Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
ip neigh  >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nPhysical port Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
sys pspeed >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nBridge Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
brctl show >> $DebugFile

br_lists=`ls /sys/class/net | grep br`
for b in $br_lists; do
        echo "[$b]" >> $DebugFile
        brctl showmacs $b >> $DebugFile
done
echo "*******************************************" >> $DebugFile

echo -e "\nRoute Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
echo -e "\n==busybox route==" >> $DebugFile
route -n >> $DebugFile
echo -e "\n==ip route==" >> $DebugFile
ip route list table all >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nRoute Rule Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
ip rule >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nFS usage" >> $DebugFile
echo "*******************************************" >> $DebugFile
df >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nFree Memory Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
cat /proc/meminfo >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nShow information on IPC facilities Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
ipcs >> $DebugFile 
ipcs -p >> $DebugFile 
ipcs -t >> $DebugFile 
echo "*******************************************" >> $DebugFile

echo -e "\niptables Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
echo -e "\n== Filter ==" >> $DebugFile
iptables -nvL >> $DebugFile
echo -e "\n== NAT ==" >> $DebugFile 
iptables -t nat -nvL >> $DebugFile
echo -e "\n== Mangle ==" >> $DebugFile
iptables -t mangle -nvL >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nip6tables Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
echo -e "\n== Filter ==" >> $DebugFile
ip6tables -nvL >> $DebugFile
echo -e "\n== Mangle ==" >> $DebugFile
ip6tables -t mangle -nvL >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nebtables Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
echo -e "\n==Filter==" >> $DebugFile
ebtables -L >> $DebugFile
echo -e "\n==Broute==" >> $DebugFile
ebtables -t broute -L >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nConnection track session Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
cat /proc/net/nf_conntrack >> $DebugFile
echo "*******************************************" >> $DebugFile

echo -e "\nnetstat Information" >> $DebugFile
echo "*******************************************" >> $DebugFile
/bin/netstat -anp >> $DebugFile
echo "*******************************************" >> $DebugFile

}

dumplog_tiny() {
	dumplog
}

