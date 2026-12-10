#!/usr/bin/env bash
# Quick check that WSL can see the iPhone through the Windows usbmuxd relay.
# Run inside WSL: bash Tools/check_device.sh

set -u

cd "$(dirname "$0")/.."

host="$(ip route list default | awk '{print $3}')"
port="${USBMUXD_PORT:-27015}"
export USBMUXD_SOCKET_ADDRESS="$host:$port"

echo "USBMUXD_SOCKET_ADDRESS=$USBMUXD_SOCKET_ADDRESS"

if timeout 5 bash -c "echo > /dev/tcp/$host/$port" 2>/dev/null; then
    echo "TCP $host:$port: OK"
else
    echo "TCP $host:$port: FALHOU"
    echo "Rode Tools/setup_device_relay.ps1 como Administrador no Windows."
fi

echo "--- idevice_id ---"
idevice_id -l 2>&1 || true

echo "--- ideviceinfo ---"
ideviceinfo 2>&1 | sed -n '1,15p' || true

echo "--- xtool devices ---"
xtool devices --no-wait 2>&1 | sed -n '1,15p' || true
