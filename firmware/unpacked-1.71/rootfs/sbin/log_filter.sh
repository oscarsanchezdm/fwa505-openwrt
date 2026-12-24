#!/bin/sh

## Apply filter fules.
## 1st line: IPv4, mask 2nd byte (1.-.3.4)
## 2nd line: MAC address with ":". mask 4th, 5th bytes (01:02:03:--:--:06)
## 3rd line: Maybe MAC address (continuous 12 hex-digits with word boundary)
## 4th line: Try to filter some IPv6 address
## 5th line: IMEI 15 digits, mask 10-13th digits

sed -r 's/([[:digit:]]{1,3})\.([[:digit:]]{1,3})\.([[:digit:]]{1,3})\.([[:digit:]]{1,3})/\1.-.\3.\4/g; \
s/([[:xdigit:]]{2}):([[:xdigit:]]{2}):([[:xdigit:]]{2}):([[:xdigit:]]{2}):([[:xdigit:]]{2}):([[:xdigit:]]{2})/\1:\2:\3:--:--:\6/g;
s/\b([[:xdigit:]]{6})([[:xdigit:]]{2})([[:xdigit:]]{2})([[:xdigit:]]{2})\b/\1----\4/g; \
s/([[:xdigit:]]{4})\:([[:xdigit:]]{0,4})\:(([[:xdigit:]]{0,4}:)*)[[:xdigit:]]{0,4}/\1:\2:-/g; \
s/(IMEI\W+)([[:digit:]]{9})([[:digit:]]{4})([[:digit:]]{2})/\1\2----\4/g' \
$1

