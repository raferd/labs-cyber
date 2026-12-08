#!/bin/bash
for i in $(seq 1 60); do
  if [ -f /opt/incidente95/.preparado ]; then echo 'Expediente preparado.'; break; fi
  sleep 1
done
if [ ! -f /opt/incidente95/.preparado ]; then echo 'Error de preparación: avise al profesor.' >&2; fi
