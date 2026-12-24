#!/bin/sh

# this scripts will write ${product} to rawdata for DA check when download
# don't call this script directly! 

cur_product=RG500L
cur_endc=`cat /etc/quectel-project-version | grep ENDC | awk '{print $3}'` 

if [ -z ${cur_endc} ];then
    echo "[rawdata]endc invalid" > /dev/kmsg
    exit 1   
fi

raw_product=`/usr/bin/rawdata_test -get 4 | grep device_info.product | awk '{print $2}'` 
raw_data=`/usr/bin/rawdata_test -get 4 | grep device_info.data | awk '{print $2}'`


if [ ${raw_product} == "[${cur_product}]" ] && [ ${raw_data} == "[${cur_endc}]" ];then
    echo "[rawdata]product_info exist:${raw_product} ${raw_data}" > /dev/kmsg
else
    echo "[rawdata]product_info not found" > /dev/kmsg
    state=`/usr/bin/rawdata_test -set 4 ${cur_product} ${cur_endc}` 
    if [ $? -ne 0 ];then
        echo "[rawdata]write product_info failed" > /dev/kmsg
    else
        echo "[rawdata]write product_info successful" > /dev/kmsg
    fi
fi
