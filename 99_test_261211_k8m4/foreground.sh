#!/bin/bash
set +x

for i in $(seq 1 60); do
    if [ -f /opt/incidente95/.preparado ]; then
        clear
        exit 0
    fi
    sleep 1
done

clear
echo "Error de inicialización. Avise al profesor."
exit 1
