#!/usr/bin/env bash

set -e

ZSHRC="$HOME/.zshrc"

touch "$ZSHRC"

START="# >>> ZXSH DECORATION >>>"
END="# <<< ZXSH DECORATION <<<"

TMP="$(mktemp)"

awk -v start="$START" -v end="$END" '
$0 == start { skip=1; next }
$0 == end { skip=0; next }
!skip { print }
' "$ZSHRC" > "$TMP"

cat "$TMP" > "$ZSHRC"
rm "$TMP"

cat >> "$ZSHRC" <<'EOF'

# >>> ZXSH DECORATION >>>

autoload -Uz colors && colors
autoload -Uz vcs_info

setopt PROMPT_SUBST
setopt AUTO_CD
setopt CORRECT
setopt INTERACTIVE_COMMENTS

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats ' %F{#CBA6F7}on %b%f'
zstyle ':vcs_info:git:*' actionformats ' %F{#F38BA8}%b|%a%f'

precmd() {
    vcs_info
}

PROMPT='%F{#CBA6F7}╭─%f %F{#F5C2E7}%n%f %F{#6C7086}@%f %F{#89B4FA}%m%f
%F{#CBA6F7}├─%f %F{#A6E3A1}%~%f${vcs_info_msg_0_}
%F{#CBA6F7}╰─%f %F{#F5C2E7}❯%f '

RPROMPT='%F{#6C7086}%D{%H:%M}%f'

# <<< ZXSH DECORATION <<<

EOF

echo "Catppuccin Zsh prompt installed."
echo "Run: source ~/.zshrc"
