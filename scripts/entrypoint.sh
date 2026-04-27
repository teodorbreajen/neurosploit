#!/bin/sh
set -eu

PORT="${NEUROSPLOIT_BIND_PORT:-8888}"
PROFILE="${NEUROSPLOIT_PROFILE:-recon}"

mkdir -p /logs /reports /workspace

if command -v neurosploit_server >/dev/null 2>&1; then
  exec neurosploit_server --host 0.0.0.0 --port "${PORT}" --profile "${PROFILE}"
else
  echo "neurosploit_server no encontrado; iniciando servidor de salud en el puerto ${PORT}"
  exec python3 /opt/neurosploit/healthserver.py
fi