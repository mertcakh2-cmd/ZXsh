#!/usr/bin/env bash

set -e

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCE="$ROOT/.termux"
TARGET="$HOME/.termux"

PINK='\033[38;5;218m'
GREEN='\033[38;5;151m'
RESET='\033[0m'

echo -e "${PINK}"
echo "╭────────────────────────────────────╮"
echo "│       ZXSH CONFIG CONNECTOR        │"
echo "╰────────────────────────────────────╯"
echo -e "${RESET}"

mkdir -p "$TARGET"

for FILE in colors.properties termux.properties font.ttf; do
    if [ ! -f "$SOURCE/$FILE" ]; then
        echo "Skipping missing $FILE"
        continue
    fi

    if [ -f "$TARGET/$FILE" ] && ! cmp -s "$SOURCE/$FILE" "$TARGET/$FILE"; then
        cp -n "$TARGET/$FILE" "$TARGET/$FILE.backup" 2>/dev/null || true
    fi

    if ! cmp -s "$SOURCE/$FILE" "$TARGET/$FILE" 2>/dev/null; then
        cp "$SOURCE/$FILE" "$TARGET/$FILE"
    fi

    echo -e "${GREEN}✓ Installed $FILE${RESET}"
done

echo ""
echo "Configuration installed."
echo "Run: termux-reload-settings"
