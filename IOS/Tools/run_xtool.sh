#!/usr/bin/env bash
# Build, register the connected iPhone, sign and install with xtool.
# Usage: bash Tools/run_xtool.sh [--configuration release] [...]

set -euo pipefail

cd "$(dirname "$0")/.."

# shellcheck disable=SC1090
. "$HOME/.local/share/swiftly/env.sh" 2>/dev/null || true

host="$(ip route list default | awk '{print $3}')"
export USBMUXD_SOCKET_ADDRESS="${USBMUXD_SOCKET_ADDRESS:-$host:27015}"

echo "USBMUXD_SOCKET_ADDRESS=$USBMUXD_SOCKET_ADDRESS"

exec xtool dev run "$@"
