#!/bin/sh
# Pakai: ./scripts/set-token.sh TOKEN-DARI-DOSEN
# Token dipakai di banner login (/etc/issue) dan keluaran /proc/medicos_topmem.
set -e
TOKEN="$1"
[ -n "$TOKEN" ] || { echo "Pakai: $0 TOKEN"; exit 1; }
case "$TOKEN" in
    *[!A-Za-z0-9_-]*) echo "Token hanya boleh huruf, angka, '-' dan '_'"; exit 1 ;;
esac
DIR="$(cd "$(dirname "$0")/.." && pwd)"
printf '%s\n' "$TOKEN" > "$DIR/board/medicos/token.txt"
echo "Token diset: $TOKEN"
