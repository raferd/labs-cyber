#!/bin/bash

for i in $(seq 1 60); do
    if [ -f /opt/incidente95/.preparado ]; then
        break
    fi
    sleep 1
done

clear

if [ ! -f /opt/incidente95/.preparado ]; then
    echo "Error de inicialización. Avise al profesor."
fi
