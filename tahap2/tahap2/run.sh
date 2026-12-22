#!/bin/bash
# Jalankan sistem MedicOS di QEMU ARM64 dengan satu perintah.
# Keluar dari QEMU: tekan Ctrl+A lalu X.
# Pakai: BR_DIR=~/buildroot ./run.sh
BR_DIR="${BR_DIR:-$HOME/buildroot}"
IMG="$BR_DIR/output/images"

[ -f "$IMG/Image" ] || { echo "Image belum ada. Jalankan ./build.sh dulu."; exit 1; }

exec qemu-system-aarch64 \
    -M virt -cpu cortex-a57 -m 512M -smp 1 -nographic \
    -kernel "$IMG/Image" \
    -append "rootwait root=/dev/vda console=ttyAMA0" \
    -netdev user,id=eth0 -device virtio-net-device,netdev=eth0 \
    -drive file="$IMG/rootfs.ext4",if=none,format=raw,id=hd0 \
    -device virtio-blk-device,drive=hd0
