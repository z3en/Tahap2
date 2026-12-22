#!/bin/sh
# Dijalankan Buildroot setelah rootfs overlay. $1 = TARGET_DIR
set -e
TARGET_DIR="$1"
BOARD="$BR2_EXTERNAL_MEDICOS_PATH/board/medicos"

TOKEN="$(tr -d ' \r\n' < "$BOARD/token.txt")"
sed "s/@TOKEN@/$TOKEN/g" "$BOARD/banner.txt" > "$TARGET_DIR/etc/issue"
cp "$TARGET_DIR/etc/issue" "$TARGET_DIR/etc/motd"
printf '%s' "$TOKEN" > "$TARGET_DIR/etc/medicos-token"

chmod 755 "$TARGET_DIR/etc/init.d/S99medicos"
