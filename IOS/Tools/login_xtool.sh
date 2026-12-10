#!/usr/bin/env bash
# Interactive Apple login for xtool. Run this in a terminal you can type into.
# Usage: bash Tools/login_xtool.sh [--mode key]

set -u

cd "$(dirname "$0")/.."

# shellcheck disable=SC1090
. "$HOME/.local/share/swiftly/env.sh" 2>/dev/null || true

echo "=== Login da Apple para o xtool ==="
echo "Conta gratuita: Apple ID + senha + codigo de 2 fatores."
echo "Conta paga: use --mode key e informe a API key."
echo

xtool auth login "$@"
status=$?

echo
if [[ $status -eq 0 ]]; then
    echo "Login concluido."
    xtool auth status || true
else
    echo "Login nao concluido (codigo $status)."
fi

echo
read -n 1 -s -r -p "Pressione qualquer tecla para fechar..."
echo
