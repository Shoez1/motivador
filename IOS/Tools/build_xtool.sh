#!/usr/bin/env bash
# Build the app with xtool from Windows/WSL.
# Run: bash Tools/build_xtool.sh [--configuration release] [--sign] [--ipa]

set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v swift >/dev/null 2>&1; then
    # swiftly installs its environment here.
    # shellcheck disable=SC1090
    . "$HOME/.local/share/swiftly/env.sh"
fi

if ! command -v xtool >/dev/null 2>&1; then
    echo "xtool was not found in PATH." >&2
    echo "Install the AppImage in /usr/local/bin/xtool and try again." >&2
    exit 1
fi

if ! command -v swift >/dev/null 2>&1; then
    echo "Swift was not found in PATH." >&2
    exit 1
fi

if ! swift sdk list 2>/dev/null | grep -qi 'darwin'; then
    echo "The Darwin Swift SDK is not installed." >&2
    echo "Run: xtool sdk install /path/to/Xcode_27.1.xip" >&2
    exit 1
fi

exec xtool dev build "$@"
