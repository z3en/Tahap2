# Ucapan selamat datang MedicOS (hanya untuk sesi interaktif)
case "$-" in *i*) ;; *) return 0 ;; esac
[ -t 1 ] || return 0

C='\033[1;36m'; G='\033[1;32m'; Y='\033[1;33m'; N='\033[0m'

printf "${G}Halo, %s! Sistem rescue MedicOS siap dipakai.${N}\n\n" "$(id -un)"
printf "${C}Kernel  :${N} %s (%s)\n" "$(uname -r)" "$(uname -m)"
printf "${C}Uptime  :${N} %s detik\n" "$(awk '{printf "%d", $1}' /proc/uptime)"
printf "${C}Memori  :${N} %s\n" "$(awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf "%d MB tersedia dari %d MB", a/1024, t/1024}' /proc/meminfo)"
printf "${C}Token   :${N} %s\n" "$(cat /etc/medicos-token 2>/dev/null)"

if [ -r /proc/medicos_topmem ]; then
    printf "\n${Y}Proses dengan memori terbesar (modul medicos_procmem):${N}\n"
    sed -n '1,8p' /proc/medicos_topmem
fi

printf "\n${Y}Alat tersedia:${N} htop, strace, smartctl, tcpdump, procmem_test\n"
printf "${Y}Coba:${N} cat /proc/medicos_topmem\n\n"
