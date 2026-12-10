#!/usr/bin/env bash
set -u

for path in client_info get_headers; do
    if [[ "$path" == "get_headers" ]]; then
        code=$(curl -sS -o /dev/null -w '%{http_code}' -X POST \
            -H 'Content-Type: application/json' -d '{}' \
            "https://mac-ani.jkcoxson.com/v3/$path" 2>/dev/null || echo "erro")
    else
        code=$(curl -sS -o /dev/null -w '%{http_code}' \
            "https://mac-ani.jkcoxson.com/v3/$path" 2>/dev/null || echo "erro")
    fi
    echo "$path: $code"
done
