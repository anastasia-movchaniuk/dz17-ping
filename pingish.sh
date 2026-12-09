#!/bin/bash

echo -e "Введите адрес сервера: "
read SERVER
fails=0

while true; do
    PING_REPLY=$(ping -c 1 -w 1 $SERVER 2>&1)

    if [ $? != 0 ]; then
        fail=true
        PING_LATENCY="--"
    else
        fail=false
        PING_LATENCY=$(echo "$PING_REPLY" | awk 'match($0, /time=([0-9\.]+) ms/, xxx) {print int(xxx[1])}')

        if [[ $PING_LATENCY -gt 100 ]]; then
            echo "Ошибка - Сервер $SERVER отвечает слишком долго ($PING_LATENCY мс)."
            break
        fi
    fi

    if $fail; then
        ((fails++))
    else
        fails=0
    fi

    echo "$PING_LATENCY мс - $SERVER"

    if [[ $fails -ge 3 ]]; then
        echo "Ошибка - Сервер $SERVER не доступен."
        break
    fi

    sleep 1
done

