#!/usr/bin/env bash
set -Eeuo pipefail

NAME="zxsh"
VERSION="${VERSION:-1.0.1}"
ARCH="all"

ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD="$ROOT/build"
DIST="$ROOT/dist"
PACKAGE="$BUILD/${NAME}_${VERSION}_${ARCH}"

echo "[ZXSH] Building user-space Debian package..."

command -v dpkg-deb >/dev/null || {
    echo "dpkg-deb is required."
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
    "$PACKAGE/opt/zxsh/.termux" \
    "$PACKAGE/opt/zxsh/.zxsh/scripts" \
    "$PACKAGE/opt/zxsh/bin"

cp -r "$ROOT/.termux/." "$PACKAGE/opt/zxsh/.termux/"
cp -r "$ROOT/.zxsh/." "$PACKAGE/opt/zxsh/.zxsh/"

cat > "$PACKAGE/opt/zxsh/bin/zxsh-setup" <<'EOF'
#!/usr/bin/env bash

set -e

SOURCE="/opt/zxsh/.zxsh/scripts"
TARGET="$HOME/.local/share/zxsh/scripts"

mkdir -p "$TARGET"
cp -r "$SOURCE/." "$TARGET/"

for SCRIPT in Decorate.sh Highlight.sh StartUp.sh; do
    bash "$TARGET/$SCRIPT"
done

echo "ZXsh installed!"
EOF

chmod 755 "$PACKAGE/opt/zxsh/bin/zxsh-setup"

cat > "$PACKAGE/DEBIAN/control" <<EOF
Package: zxsh
Version: $VERSION
Section: shells
Priority: optional
Architecture: $ARCH
Maintainer: ZXsh Contributors
Depends: zsh, bash
Description: Catppuccin Mocha Zsh environment
 User-space Zsh customization package.
EOF

dpkg-deb --build --root-owner-group \
    "$PACKAGE" \
    "$DIST/${NAME}_${VERSION}_${ARCH}.deb"

echo ""
echo "Build successful!"
echo "Package: dist/${NAME}_${VERSION}_${ARCH}.deb"
