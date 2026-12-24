#!/bin/sh
while true
do
echo 5Gtemp
for i in 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19
do
        ##echo thermal_zone$i
        ##cat /sys/class/thermal/thermal_zone$i/temp
	thermal_core=$(thermal_core soc 2>/dev/null | grep TZ$i: | awk '{print $2}')
	thermal_value=$(cat /sys/class/thermal/thermal_zone$i/temp)
	echo $thermal_core:$thermal_value
done
ra0=$(iwpriv ra0 stat 2>/dev/null |grep CurrentTemperature | awk '{print $3}')
rai0=$(iwpriv rai0 stat 2>/dev/null |grep CurrentTemperature | awk '{print $3}')
mutt1=`cat /sys/class/thermal/cooling_device1/cur_state`
mutt2=`cat /sys/class/thermal/cooling_device2/cur_state`
mutt_noims1=`cat /sys/class/thermal/cooling_device3/cur_state`
mutt_noims2=`cat /sys/class/thermal/cooling_device4/cur_state`

thermal_cupfreq0=`cat /sys/class/thermal/cooling_device8/cur_state`
thermal_devfreq0=`cat /sys/class/thermal/cooling_device0/cur_state`

cf0=`cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq`
cf1=`cat /sys/devices/system/cpu/cpu1/cpufreq/scaling_cur_freq`
cf2=`cat /sys/devices/system/cpu/cpu2/cpufreq/scaling_cur_freq`
cf3=`cat /sys/devices/system/cpu/cpu3/cpufreq/scaling_cur_freq`

tx_pwr_pa1=`cat /sys/class/thermal/cooling_device5/cur_state`
tx_pwr_pa2=`cat /sys/class/thermal/cooling_device6/cur_state`
scg_off_pa2=`cat /sys/class/thermal/cooling_device7/cur_state`
echo ra0:$ra0
echo rai0:$rai0
echo -n "mutt1=$mutt1, "
echo -n "mutt2=$mutt2, "
echo -n "mutt_noims1=$mutt_noims1, "
echo "mutt_noims2=$mutt_noims2"

echo -n "tx-pwr-pa1=$tx_pwr_pa1, "
echo -n "tx-pwr-pa2=$tx_pwr_pa2, "
echo "scg_off_pa2=$scg_off_pa2"

echo -n "thermal-cpufreq-0=$thermal_cupfreq0, "
echo "thermal-devfreq-0=$thermal_devfreq0, "
echo "cpuf0=$cf0, cpuf1=$cf1, cpuf2=$cf2, cpuf3=$cf3"

echo "---Memory monitor---"
free

sleep 2
done


