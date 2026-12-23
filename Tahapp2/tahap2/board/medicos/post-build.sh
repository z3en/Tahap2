#!/bin/sh
# Dijalankan Buildroot setelah rootfs overlay. $1 = TARGET_DIR
set -e
TARGET_DIR="$1"
BOARD="$BR2_EXTERNAL_MEDICOS_PATH/board/medicos"

TOKEN="$(tr -d ' \r\n' < "$BOARD/token.txt")"
sed "s/@TOKEN@/$TOKEN/g" "$BOARD/banner.txt" > "$TARGET_DIR/etc/issue"
sed "s/@TOKEN@/$TOKEN/g" "$BOARD/motd.txt" > "$TARGET_DIR/etc/motd"
printf '%s' "$TOKEN" > "$TARGET_DIR/etc/medicos-token"

chmod 755 "$TARGET_DIR/etc/init.d/S99medicos"

cat << 'EOF' >> "${TARGET_DIR}/etc/profile"
export PS1='\033[01;32m\u@\h\033[00m:\033[01;34m\w\033[00m\$ '
EOF


