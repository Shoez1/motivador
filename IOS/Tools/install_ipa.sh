#!/usr/bin/env bash
# Install the built IPA on the connected iPhone through the Windows usbmuxd relay.
# Usage: bash Tools/install_ipa.sh [caminho/para/App.ipa] [outros argumentos do xtool install]

set -euo pipefail

cd "$(dirname "$0")/.."

if [[ $# -gt 0 && "$1" != -* ]]; then
    ipa="$1"
    shift
else
    ipa="xtool/Motivador.ipa"
fi

if [[ ! -f "$ipa" ]]; then
    echo "IPA não encontrado: $ipa" >&2
    echo "Gere com: bash Tools/build_xtool.sh --configuration release --sign --ipa" >&2
    exit 1
fi

host="$(ip route list default | awk '{print $3}')"
export USBMUXD_SOCKET_ADDRESS="${USBMUXD_SOCKET_ADDRESS:-$host:27015}"

echo "Instalando $ipa em $USBMUXD_SOCKET_ADDRESS"
exec xtool install "$ipa" "$@"
