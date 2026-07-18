#!/bin/bash
MAX_DIFF=5

echo "Write system time to RTC"
hwclock --systohc --localtime || exit 1
SYS_SEC=$(date +%s)
RTC_TIME=$(hwclock --show)
echo "RTC raw time: ${RTC_TIME}"
RTC_SEC=$(date -d "${RTC_TIME}" +%s 2>/dev/null)
if [ -z "$RTC_SEC" ]; then
    echo "RTC time parse failed"
    exit 1
fi
echo "RTC SEC: ${RTC_SEC}"
echo "SYS SEC: ${SYS_SEC}"
DIFF=$((RTC_SEC - SYS_SEC))
ABS_DIFF=${DIFF#-}
if [ "$ABS_DIFF" -gt "$MAX_DIFF" ]; then
    echo "RTC time difference too large: ${DIFF}s"
    exit 1
fi
touch /run/pass/$(basename "$0").pass
exit 0