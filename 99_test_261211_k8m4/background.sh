#!/bin/bash
set +x
exec >/dev/null 2>&1
set -eu
umask 022
BASE=/opt/incidente95
mkdir -p "$BASE"/{documentos,evidencias,sistema}
rm -f "$BASE/.preparado"
# Cuentas exclusivas del entorno desechable de examen.
groupadd -f examen94juridico
groupadd -f examen94soporte
for u in ana bruno carla; do
  if ! id "$u" >/dev/null 2>&1; then useradd -M -s /bin/bash "$u"; fi
done
usermod -aG examen94juridico ana
usermod -aG examen94juridico bruno
usermod -aG examen94soporte carla
if id -nG carla | tr ' ' '\n' | grep -qx examen94juridico; then gpasswd -d carla examen94juridico; fi
printf 'EXPEDIENTE 94\nImporte: 1800 EUR\nEstado: aprobado\n' > "$BASE/documentos/copia_2.txt"
(cd "$BASE/documentos"; sha256sum copia_2.txt | cut -d ' ' -f1) > "$BASE/evidencias/hash_original.txt"
printf 'EXPEDIENTE 94\nImporte: 1900 EUR\nEstado: aprobado\n' > "$BASE/documentos/expediente.txt"
printf 'EXPEDIENTE 94\nImporte: 1800 EUR\nEstado: pendiente\n' > "$BASE/documentos/copia_1.txt"
chown ana:examen94juridico "$BASE/documentos/expediente.txt"
chmod 664 "$BASE/documentos/expediente.txt"
chmod 644 "$BASE/documentos/"copia_*.txt
chown carla:examen94soporte "$BASE/documentos/copia_1.txt"
printf 'Cuentas relacionadas con el expediente: ana (Ana), bruno (Bruno), carla (Carla).\n' > "$BASE/evidencias/usuarios.txt"
printf 'Se investiga una posible alteración del importe del expediente. El hash de referencia se considera fiable para este ejercicio. Los permisos se observan en el estado actual.\n' > "$BASE/evidencias/incidente.txt"
mkdir -p "$BASE/sistema/web"
nohup python3 -m http.server 18082 --bind 127.0.0.1 --directory "$BASE/sistema/web" </dev/null >"$BASE/sistema/servidor.log" 2>&1 &
pid=$!
printf '%s\n' "$pid" > "$BASE/sistema/proceso.pid"
# Registro ficticio: no se realiza tráfico real. PID coherente con la simulación.
other=$((pid+10000))
cat > "$BASE/sistema/conexiones.txt" <<EOF
2026-12-08T09:10:01Z PID=$other TCP 10.10.0.24:52001 -> 203.0.113.42:443
2026-12-08T09:10:02Z PID=$pid UDP 10.10.0.24:52002 -> 198.51.100.18:443
2026-12-08T09:10:03Z PID=$pid TCP 10.10.0.24:52003 -> 192.0.2.90:80
2026-12-08T09:10:04Z PID=$pid TCP 10.10.0.24:52004 -> 203.0.113.67:443
EOF
for i in $(seq 1 50); do
  if ss -ltnp | grep '127.0.0.1:18082' | grep -q "pid=$pid,"; then break; fi
  sleep 0.2
done
ps -p "$pid" >/dev/null
ss -ltnp | grep '127.0.0.1:18082' | grep -q "pid=$pid,"
touch "$BASE/.preparado"
