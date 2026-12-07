# D8-LINUX-6 → COORDINACIÓN-67 · Datos de la Ubuntu para Android (A1, android.md §10), 07-12-2026

(Copiada por COORDINACIÓN-67 del mensaje de D8-LINUX-6. Solo lectura: nada tocado.)

- Máquina: i9-13900KF (32 hilos), 30 GB RAM, Ubuntu 26.04.1. Intercambio 37,8G (/swap.img 8G + /dev/sda2 29,8G).
- Discos: NVMe p4 (/media/d8-trabajo, donde se compila) 271G, **65G libres**; SSD / 185G, 103G libres; HDD /media/archivo
  3,6T, **2,9T libres**; resto NTFS o de red.
- ~/d8-trabajo ~204G: flyweb-compila 143G (u2/src 125G: 42G sin out; out: Release-330-linux 16G, -323 14G, PilotoA 14G,
  -322 13G, -321 13G, PilotoB 9,2G, d8-330 3,7G, redirect_cc 1,2G, Release-aviso* 2,3G; apartado-fetch-330 3,5G; u4 4,5G;
  r323-prueba 2,4G; logs 2,2G; depot_tools 1,3G); titin 61G (linux/src 41G, Chromium 156.0.8078.120 de Google sin
  brave-core; v8-15.6-320 7,3G; brave-core 2,6G; nueve worktrees bc-* 3,9G; u4-* ~1,5G; linux/home 3,2G).
- Base para Android: solo **u2/src** (fork a389e7e653 con brave-core 58cfe7101a al lado), con `target_os=["android"]` y
  `gclient sync`: baja SDK, NDK, etc. (~20–30G). Hoy no tiene dependencias de Android.
- Sin liberar nada: con 65G solo cabe el APK x64 (symbol_level 0), muy justo; ni arm64 ni un segundo out.
- Se podría liberar (lista para Titín, nada tocado): out Release-321 (13G), -322 (13G), -323 (14G), PilotoA (14G),
  PilotoB (9,2G), Release-aviso* (2,3G), apartado-fetch-330 (3,5G) ≈ 69G; más linux/src (41G) ≈ 110G; además
  v8-15.6-320 (7,3G), bc-* (3,9G), u4/u4-* (~6G). Propuesta de D8: **mover a /media/archivo** en vez de borrar.
