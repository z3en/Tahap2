#!/bin/bash
# Build sistem MedicOS (Tahap 2). Jalankan sebagai USER BIASA, bukan root.
# Pakai: BR_DIR=~/buildroot ./build.sh
set -e

if [ "$(id -u)" -eq 0 ]; then
    echo "Jangan jalankan Buildroot sebagai root." >&2
    exit 1
fi

EXT="$(cd "$(dirname "$0")" && pwd)"
BR_DIR="${BR_DIR:-$HOME/buildroot}"
[ -f "$BR_DIR/Makefile" ] || { echo "Buildroot tidak ditemukan di $BR_DIR (set BR_DIR)"; exit 1; }

cd "$BR_DIR"

if [ -f "$EXT/configs/medicos_defconfig" ]; then
    # Build ulang dari defconfig kelompok
    make BR2_EXTERNAL="$EXT" medicos_defconfig
else
    # Pertama kali: defconfig QEMU bawaan + kustomisasi MedicOS
    TMP="$(mktemp)"
    cat "$BR_DIR/configs/qemu_aarch64_virt_defconfig" "$EXT/configs/medicos.fragment" > "$TMP"
    make BR2_EXTERNAL="$EXT" BR2_DEFCONFIG="$TMP" defconfig
    make savedefconfig BR2_DEFCONFIG="$EXT/configs/medicos_defconfig"
    rm -f "$TMP"
    echo ">> defconfig kelompok disimpan: configs/medicos_defconfig (commit ke Git)"
fi

make -j"$(nproc)" 2>&1 | tee "$EXT/build.log"

echo
ls -lh "$BR_DIR/output/images/"
echo "Selesai. Jalankan: $EXT/run.sh"
