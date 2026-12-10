#!/usr/bin/env bash
# Install the Darwin Swift SDK from Xcode.xip. Run inside WSL.
# Usage: bash Tools/install_xtool_sdk.sh /mnt/x/Xcode/Xcode_27.1.xip

set -euo pipefail

cd "$(dirname "$0")/.."

if [[ $# -lt 1 ]]; then
    echo "Uso: bash Tools/install_xtool_sdk.sh /caminho/para/Xcode_27.1.xip" >&2
    exit 1
fi

xip="$1"

if [[ ! -f "$xip" ]]; then
    echo "Arquivo não encontrado: $xip" >&2
    exit 1
fi

if ! command -v xtool >/dev/null 2>&1; then
    echo "xtool não encontrado no PATH." >&2
    exit 1
fi

echo "Tamanho do Xcode.xip: $(du -h "$xip" | cut -f1)"
echo "Espaço livre no disco do WSL:"
df -h /

if ! command -v swift >/dev/null 2>&1; then
    # shellcheck disable=SC1090
    . "$HOME/.local/share/swiftly/env.sh"
fi

xtool sdk install "$xip" --slim

swift sdk list
