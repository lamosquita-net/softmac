/* FlyFUSE: aviso. Enseña una ventana con un título y un texto, y vuelve sin esperar a que se cierre.
 * Lo usan mount_exfat y mount_ntfs-3g para decir por qué un disco se ha montado solo para leer.
 * Uso: aviso <título> <texto> */
#include <CoreFoundation/CoreFoundation.h>

int main(int argc, char **argv)
{
    CFStringRef t, x;
    CFURLRef icono;
    if (argc != 3) return 2;
    t = CFStringCreateWithCString(NULL, argv[1], kCFStringEncodingUTF8);
    x = CFStringCreateWithCString(NULL, argv[2], kCFStringEncodingUTF8);
    if (!t || !x) return 1;
    icono = CFURLCreateWithFileSystemPath(NULL,
        CFSTR("/Library/Filesystems/fusefs.fs/Contents/Resources/FlyFUSE-disco.icns"), kCFURLPOSIXPathStyle, false);
    return CFUserNotificationDisplayNotice(0, kCFUserNotificationNoteAlertLevel, icono, NULL, NULL, t, x,
                                           CFSTR("Aceptar")) == 0 ? 0 : 1;
}
