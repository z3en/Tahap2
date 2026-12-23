# MedicOS Tahap 2: Buildroot ARM64 (Topik 4)

Sistem rescue minimal berbasis **Buildroot** yang berjalan di **QEMU ARM64**, dengan **BusyBox init**. Termasuk satu modifikasi kernel **B1**: modul `medicos_procmem` yang membuat entri `/proc/medicos_topmem` berisi N proses dengan memori (RSS) terbesar.

> Hasil build Tahap 2 berupa **image** (`Image` + `rootfs.ext4`), bukan ISO. Cara menjalankannya lewat `run.sh`.

## Ketentuan Topik 4

| Item | Nilai |
|---|---|
| Use case | Sistem rescue minimal |
| Paket kunci | strace, htop, smartmontools, tcpdump |
| Modifikasi kernel | B1: modul `/proc` N proses dengan memori terbesar |
| Arsitektur | ARM64 (`qemu_aarch64_virt`) |
| Init | BusyBox init |

## ISI PROYEK

```text
tahap2/
├── external.desc, external.mk, Config.in     # br2-external tree
├── build.sh, run.sh                          # build dan jalankan dengan satu perintah
├── scripts/set-token.sh                      # isi token dosen
├── configs/
│   ├── medicos.fragment                      # kustomisasi di atas defconfig QEMU
│   └── medicos_defconfig                     # dibuat otomatis saat build pertama (commit!)
├── board/medicos/
│   ├── token.txt, banner.txt, motd.txt       # banner login, ASCII art selamat datang, token
│   ├── users.table                           # pengguna non-root (medic)
│   ├── linux.fragment                        # pengurangan kernel
│   ├── post-build.sh
│   └── overlay/etc/                          # init.d/S99medicos (layanan) dan profile.d/medicos-welcome.sh (ucapan login)
└── package/
    ├── medicos-procmem/                      # modul kernel B1
    └── medicos-procmem-test/                 # program uji user space
```

## Langkah Build dari Nol

Semua perintah dijalankan sebagai **user biasa** (Buildroot tidak boleh dijalankan sebagai root).

### 1. Pasang kebutuhan host

```bash
sudo apt update
sudo apt install -y build-essential git wget cpio unzip rsync bc file \
    libncurses-dev libssl-dev bison flex python3 qemu-system-arm
```

### 2. Unduh Buildroot (versi LTS yang ditetapkan dosen)

```bash
cd ~
wget https://buildroot.org/downloads/buildroot-<VERSI>.tar.gz
tar xf buildroot-<VERSI>.tar.gz
mv buildroot-<VERSI> buildroot
```

Ganti `<VERSI>` dengan versi dari dosen. Opsional, unduh semua sumber dulu supaya build tidak terhenti oleh koneksi:

```bash
cd ~/buildroot && make qemu_aarch64_virt_defconfig && make source
```

### 3. Ambil repositori dan isi token

```bash
cd ~
git clone <URL repositori kelompok>
cd <repo>/tahap2
./scripts/set-token.sh <TOKEN-DARI-DOSEN>
```

### 4. Build

Kalau muncul `Permission denied`, jalankan dulu `chmod +x build.sh run.sh scripts/*.sh` (berkas yang diunggah lewat web GitHub kehilangan izin eksekusi).

```bash
BR_DIR=~/buildroot ./build.sh
```

Build pertama memakan waktu sekitar 1 sampai 2 jam dan butuh internet. Pada build pertama, `configs/medicos_defconfig` dibuat otomatis (hasil `make savedefconfig`). **Commit berkas itu ke Git**, supaya build berikutnya dan anggota lain memakai konfigurasi yang sama.

Hasilnya di `~/buildroot/output/images/`: `Image` (kernel) dan `rootfs.ext4` (root filesystem).

### 5. Jalankan di QEMU

```bash
BR_DIR=~/buildroot ./run.sh
```

Login sebagai `root` (tanpa sandi) atau `medic` / `medic`. Banner login memuat token kelompok. Setelah login tampil ASCII art MedicOS, ucapan selamat datang, info kernel dan memori, serta daftar proses dengan memori terbesar. Teksnya bisa diubah di `board/medicos/motd.txt` dan `overlay/etc/profile.d/medicos-welcome.sh`. Keluar dari QEMU dengan `Ctrl+A` lalu `X`.

## Pengujian

Di dalam QEMU:

```bash
# layanan otomatis dan modul termuat
lsmod
dmesg | grep medicos
cat /var/log/medicos-diag.log

# modifikasi kernel B1
cat /proc/medicos_topmem
procmem_test

# paket kunci
strace -c ls
htop
smartctl --version
tcpdump --version
```

Contoh keluaran `/proc/medicos_topmem`:

```text
MedicOS: 5 proses dengan memori terbesar (RSS)
token: <TOKEN>
No   PID     RSS(kB)    Nama
1    142     3120       htop
...
```

Ubah jumlah proses lewat parameter modul: `rmmod medicos_procmem; modprobe medicos_procmem n=8 token=<TOKEN>`.

## Mengurangi Kernel (menuconfig)

1. Simpan ukuran kernel bawaan sebagai pembanding (build terpisah, tidak mengganggu build utama):
   ```bash
   cd ~/buildroot
   make O=$HOME/br-baseline qemu_aarch64_virt_defconfig
   make O=$HOME/br-baseline linux
   ls -l $HOME/br-baseline/images/Image
   ```
2. Telusuri fitur yang bisa dimatikan: `make linux-menuconfig`.
3. Catat simbol yang dimatikan beserta alasannya di `board/medicos/linux.fragment` (format `# CONFIG_XXX is not set`), lalu `make` ulang.
4. Bandingkan `ls -l output/images/Image` dengan ukuran bawaan untuk laporan.

## Data Pengukuran untuk Tahap 3

| Metrik | Perintah |
|---|---|
| Ukuran image | `ls -l output/images/Image output/images/rootfs.ext4` |
| RAM saat idle | `free -m` (di dalam QEMU) |
| Waktu boot | `dmesg \| tail -n 3` (stempel waktu baris terakhir), atau catat waktu dari menekan Enter di `run.sh` sampai muncul login |
| Jumlah paket | `cut -d, -f1 output/build/packages-file-list.txt \| sort -u \| wc -l` |
| Port terbuka | `netstat -tuln` (di dalam QEMU) |

## Troubleshooting

| Masalah | Penyebab | Solusi |
|---|---|---|
| "Jangan jalankan Buildroot sebagai root" | Dijalankan dengan sudo atau user root | Jalankan sebagai user biasa |
| `qemu-system-aarch64: command not found` | QEMU belum terpasang | `sudo apt install qemu-system-arm` |
| Build berhenti saat mengunduh | Koneksi putus | Jalankan `./build.sh` lagi, atau `make source` dulu |
| `modprobe: module not found` di QEMU | Modul tidak ter-build | Cek `BR2_PACKAGE_MEDICOS_PROCMEM=y` di defconfig dan `build.log` |
| `/proc/medicos_topmem` tidak ada | Modul belum dimuat | `modprobe medicos_procmem` lalu `dmesg \| tail` |
| Layar QEMU kosong | Console salah | Pastikan `console=ttyAMA0` di `run.sh` |
