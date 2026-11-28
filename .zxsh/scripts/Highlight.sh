#!/usr/bin/env bash

set -e

PINK='\033[38;5;218m'
GREEN='\033[38;5;151m'
RESET='\033[0m'

echo -e "${PINK}"
echo "╭────────────────────────────────────╮"
echo "│       ZXSH SYNTAX HIGHLIGHT        │"
echo "╰────────────────────────────────────╯"
echo -e "${RESET}"

if command -v pkg >/dev/null 2>&1; then
    pkg install -y zsh-syntax-highlighting
elif command -v apt-get >/dev/null 2>&1; then
    if [ "$(id -u)" -eq 0 ]; then
        apt-get update
        apt-get install -y zsh-syntax-highlighting
    else
        sudo apt-get update
        sudo apt-get install -y zsh-syntax-highlighting
    fi
elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm zsh-syntax-highlighting
elif command -v apk >/dev/null 2>&1; then
    apk add zsh-syntax-highlighting
else
    echo "Unsupported package manager."
    exit 1
fi

PLUGIN=""

for FILE in \
    "${PREFIX:-/usr}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
    if [ -f "$FILE" ]; then
        PLUGIN="$FILE"
        break
    fi
done

if [ -z "$PLUGIN" ]; then
    echo "Could not locate the plugin."
    exit 1
fi

ZSHRC="$HOME/.zshrc"

touch "$ZSHRC"

START="# >>> ZXSH HIGHLIGHT >>>"
END="# <<< ZXSH HIGHLIGHT <<<"

TMP="$(mktemp)"

awk -v start="$START" -v end="$END" '
$0 == start { skip=1; next }
$0 == end { skip=0; next }
!skip { print }
' "$ZSHRC" > "$TMP"

cat "$TMP" > "$ZSHRC"
rm "$TMP"

cat >> "$ZSHRC" <<EOF

# >>> ZXSH HIGHLIGHT >>>

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)

ZSH_HIGHLIGHT_STYLES[command]='fg=#A6E3A1,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#89B4FA,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=#89B4FA'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#CBA6F7,bold'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#F38BA8,bold'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#CBA6F7,bold'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#A6E3A1'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#A6E3A1'
ZSH_HIGHLIGHT_STYLES[path]='fg=#89B4FA,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#F5C2E7'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#F9E2AF'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#F5C2E7'
ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=#89B4FA,bold'
ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=#CBA6F7,bold'

source '$PLUGIN'

# <<< ZXSH HIGHLIGHT <<<

EOF

echo -e "${GREEN}✓ Catppuccin highlighting installed!${RESET}"
echo "Run: source ~/.zshrc"
