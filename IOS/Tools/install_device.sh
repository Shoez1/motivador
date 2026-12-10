#!/usr/bin/env bash
# Try to build, sign and install a few times: xtool's Anisette service is flaky.
# Usage: bash Tools/install_device.sh [--configuration release]

set -uo pipefail

cd "$(dirname "$0")/.."

attempts="${XTOOL_ATTEMPTS:-5}"
args=("$@")

for ((i = 1; i <= attempts; i++)); do
    echo "=== tentativa $i de $attempts ==="
    if bash Tools/run_xtool.sh "${args[@]}"; then
        echo "INSTALADO COM SUCESSO"
        exit 0
    fi
    echo "--- tentativa $i falhou; aguardando ---"
    sleep 8
done

echo "FALHOU APOS $attempts TENTATIVAS"
exit 1
