/* FlyFUSE: ext4.util, la sonda de ext2, ext3 y ext4 para DiskArbitration (Mac OS X 10.5).
 * DiskArbitration la llama como root:  ext4.util -p disk2s1 removable|fixed readonly|writable
 * Si el volumen es de Linux escribe su nombre y sale con FSUR_RECOGNIZED; si no, FSUR_UNRECOGNIZED.
 * Solo lee el disco. Licencia MIT. */
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/loadable_fs.h>

int main(int argc, char *argv[])
{
	char disp[256];
	unsigned char s[1024];            /* el superbloque, en little-endian */
	int fd, r;
	if (argc < 3 || strcmp(argv[1], "-p") != 0 || strchr(argv[2], '/') || strlen(argv[2]) > 200)
		return FSUR_INVAL;
	snprintf(disp, sizeof disp, "/dev/%s", argv[2]);
	if ((fd = open(disp, O_RDONLY)) < 0) return FSUR_IO_FAIL;
	r = pread(fd, s, sizeof s, 1024);
	close(fd);
	if (r != sizeof s || s[56] != 0x53 || s[57] != 0xEF) return FSUR_UNRECOGNIZED;
	/* La marca son solo dos bytes: que lo demás también cuadre. Y no un diario suelto (s_feature_incompat, bit 3) */
	if (s[25] || s[26] || s[27] || s[24] > 6 || !(s[32] | s[33] | s[34] | s[35]) || (s[96] & 8)) return FSUR_UNRECOGNIZED;
	s[136] = 0;
	printf("%s", s[120] ? (char *) s + 120 : "Linux");
	return FSUR_RECOGNIZED;
}
