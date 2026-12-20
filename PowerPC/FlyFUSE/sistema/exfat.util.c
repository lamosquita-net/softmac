/* FlyFUSE: exfat.util, la sonda de exFAT para DiskArbitration (Mac OS X 10.5).
 * DiskArbitration la llama como root:  exfat.util -p disk2s1 removable|fixed readonly|writable
 * Si el volumen es exFAT escribe su nombre y sale con FSUR_RECOGNIZED; si no, FSUR_UNRECOGNIZED.
 * No escribe nada en el disco: lo abre solo para leer. Licencia MIT (libexfat: GPL 2 o posterior). */
#include <exfat.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/loadable_fs.h>

int main(int argc, char *argv[])
{
	char disp[256], sector[512];
	struct exfat ef;
	const char *nombre;
	int fd;

	if (argc < 3 || strcmp(argv[1], "-p") != 0 || strchr(argv[2], '/') || strlen(argv[2]) > 200)
		return FSUR_INVAL;
	snprintf(disp, sizeof disp, "/dev/%s", argv[2]);
	/* Primero la firma, para no despertar a libexfat con discos que no son suyos */
	fd = open(disp, O_RDONLY);
	if (fd < 0) return FSUR_IO_FAIL;
	if (read(fd, sector, sizeof sector) != sizeof sector || memcmp(sector + 3, "EXFAT   ", 8) != 0) {
		close(fd);
		return FSUR_UNRECOGNIZED;
	}
	close(fd);
	if (exfat_mount(&ef, disp, "ro") != 0) {
		/* Es exFAT pero no se deja leer: se reconoce igual y el montaje dirá qué pasa */
		printf("EXFAT");
		return FSUR_RECOGNIZED;
	}
	nombre = exfat_get_label(&ef);
	printf("%s", nombre && *nombre ? nombre : "EXFAT");
	exfat_unmount(&ef);
	return FSUR_RECOGNIZED;
}
