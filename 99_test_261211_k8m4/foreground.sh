#!/bin/bash

for i in $(seq 1 60); do
    [ -f /opt/incidente95/.preparado ] && break
    sleep 1
done

[ -f /opt/incidente95/.preparado ] && clear || echo " " #echo "Error de inicialización. Avise al profesor."
