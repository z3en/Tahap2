/* Program uji: membaca /proc/medicos_topmem dan memeriksa baris token. */
#include <stdio.h>
#include <string.h>

int main(void)
{
	const char *path = "/proc/medicos_topmem";
	char line[256];
	int lines = 0, has_token = 0, has_proc = 0;
	FILE *f = fopen(path, "r");

	if (!f) {
		perror(path);
		fprintf(stderr, "Modul belum dimuat? Jalankan: modprobe medicos_procmem\n");
		return 1;
	}

	while (fgets(line, sizeof(line), f)) {
		fputs(line, stdout);
		lines++;
		if (strstr(line, "token:"))
			has_token = 1;
		if (lines > 3)
			has_proc = 1;
	}
	fclose(f);

	if (!has_token) {
		fprintf(stderr, "GAGAL: baris token tidak ditemukan\n");
		return 2;
	}
	if (!has_proc) {
		fprintf(stderr, "GAGAL: tidak ada data proses\n");
		return 3;
	}
	printf("OK: %d baris dibaca, token ditemukan\n", lines);
	return 0;
}
