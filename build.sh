#!/usr/bin/env bash
set -Eeuo pipefail

NAME="zxsh"
VERSION="${VERSION:-1.0.0}"
ARCH="all"

ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD="$ROOT/build"
DIST="$ROOT/dist"
PACKAGE="$BUILD/${NAME}_${VERSION}_${ARCH}"

echo "[ZXSH] Starting Debian build..."

command -v dpkg-deb >/dev/null || {
    echo "ERROR: dpkg-deb is required."
    exit 1
}

for FILE in \
    .termux/colors.properties \
    .termux/termux.properties \
    .zxsh/scripts/Connect-dot-termux.sh \
    .zxsh/scripts/Decorate.sh \
    .zxsh/scripts/Highlight.sh \
    .zxsh/scripts/StartUp.sh
do
    [ -f "$ROOT/$FILE" ] || {
        echo "Missing: $FILE"
        exit 1
    }
done

rm -rf "$BUILD"
mkdir -p "$DIST"

mkdir -p \
    "$PACKAGE/DEBIAN" \
    "$PACKAGE/usr/share/zxsh/.termux" \
    "$PACKAGE/usr/share/zxsh/.zxsh/scripts" \
    "$PACKAGE/usr/bin" \
    "$PACKAGE/usr/share/doc/zxsh"

cp -r "$ROOT/.termux/." "$PACKAGE/usr/share/zxsh/.termux/"
cp -r "$ROOT/.zxsh/." "$PACKAGE/usr/share/zxsh/.zxsh/"

cp "$ROOT/README.md" "$PACKAGE/usr/share/doc/zxsh/" 2>/dev/null || true
cp "$ROOT/LICENSE" "$PACKAGE/usr/share/doc/zxsh/copyright" 2>/dev/null || true

cat > "$PACKAGE/DEBIAN/control" <<EOF
Package: zxsh
Version: $VERSION
Section: shells
Priority: optional
Architecture: all
Maintainer: ZXsh Contributors
Depends: zsh, bash
Description: Catppuccin Mocha Zsh environment
 A themed Zsh environment with custom prompt,
 syntax highlighting and startup configuration.
EOF

cat > "$PACKAGE/usr/bin/zxsh-setup" <<'EOF'
#!/usr/bin/env bash

set -e

SOURCE="/usr/share/zxsh/.zxsh/scripts"
TARGET="$HOME/.local/share/zxsh/scripts"

mkdir -p "$TARGET"
cp -r "$SOURCE/." "$TARGET/"

bash "$TARGET/Decorate.sh"
bash "$TARGET/Highlight.sh"
bash "$TARGET/StartUp.sh"

echo "ZXsh configuration installed!"
EOF

chmod 755 "$PACKAGE/usr/bin/zxsh-setup"

dpkg-deb --build --root-owner-group \
    "$PACKAGE" \
    "$DIST/${NAME}_${VERSION}_${ARCH}.deb"

echo ""
echo "================================"
echo " ZXSH DEBIAN BUILD SUCCESSFUL"
echo "================================"
echo ""
echo "Output: dist/${NAME}_${VERSION}_${ARCH}.deb"
