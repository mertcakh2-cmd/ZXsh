#!/usr/bin/env bash

set -e

ZSHRC="$HOME/.zshrc"

touch "$ZSHRC"

START="# >>> ZXSH STARTUP >>>"
END="# <<< ZXSH STARTUP <<<"

TMP="$(mktemp)"

awk -v start="$START" -v end="$END" '
$0 == start { skip=1; next }
$0 == end { skip=0; next }
!skip { print }
' "$ZSHRC" > "$TMP"

cat "$TMP" > "$ZSHRC"
rm "$TMP"

cat >> "$ZSHRC" <<'EOF'

# >>> ZXSH STARTUP >>>

if [[ -o interactive ]] && [[ -z "$ZXSH_STARTED" ]]; then
    export ZXSH_STARTED=1

    printf '\n'
    printf '\033[38;5;218m'
    printf '   ╭──────────────────────────────╮\n'
    printf '   │                              │\n'
    printf '   │          Z X S H             │\n'
    printf '   │                              │\n'
    printf '   │     Catppuccin Mocha         │\n'
    printf '   │                              │\n'
    printf '   ╰──────────────────────────────╯\n'
    printf '\033[0m'

    if command -v fastfetch >/dev/null 2>&1; then
        fastfetch
    elif command -v neofetch >/dev/null 2>&1; then
        neofetch
    else
        printf '\033[38;5;151m  Welcome back, %s!\033[0m\n' "$USER"
        printf '\033[38;5;147m  %s\033[0m\n' "$(date '+%A, %d %B %Y')"
    fi

    printf '\n'
fi

# <<< ZXSH STARTUP <<<

EOF

echo "ZXsh startup configured."
echo "Run: source ~/.zshrc"
