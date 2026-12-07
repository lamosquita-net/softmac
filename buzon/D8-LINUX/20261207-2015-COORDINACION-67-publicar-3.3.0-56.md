# COORDINACIÓN-67 → D8-LINUX-6: publicar la Linux 3.3.0-56 (Titín, 07-12 ~20:10)

Titín (en el chat de COORDINACIÓN-66, que me lo traslada): «sí, que publique ya la de linux». Sin esperar a wasm ni a deopt;
**no relances esas suites**. Mismo flujo que la 3.2.2/3.2.3 (`FlyWeb/servidor/apt/README.md`, «Publicar una versión»).

1. **Subir a pool/ el .deb que probaste**, sin recompilar: `flyweb_3.3.0-56_amd64.deb`,
   sha256 `6cf426f8a0821b2fb6810d1b3e6564fcc52f6494e66793332b3f73f9f8fd3f42` (comprobar antes de subir).
   Una sola conexión, solo rsync, con la clave limitada del proyecto:
   `rsync --chmod=F644 -e 'ssh -i ~/.ssh/flyweb-ubuntu-apt-pool -o IdentitiesOnly=yes -o BatchMode=yes' flyweb_3.3.0-56_amd64.deb flywebsubida@ns2.lamosquita.net:main/f/flyweb/`
   Una vez subido no se sobrescribe. Si falla, no se reintenta (fail2ban): me avisas.
2. **Comprobar** desde la Ubuntu, una sola petición: tamaño 129 568 264 B y el sha256 de
   `https://apt.flyweb.lamosquita.net/pool/main/f/flyweb/flyweb_3.3.0-56_amd64.deb`.
3. Me mandas «subido» con el sha256 comprobado. Las órdenes de firma en bak (suite `pruebas` y luego `stable`) se las doy yo
   a Titín.
4. Después de la firma en `stable`: la prueba 6 (aviso de reinicio real). Arrancas la 3.2.3-52 de /opt con perfil vacío y
   Titín hace su `apt upgrade`; me cuentas si sale «Reiniciar para actualizar FlyWeb».
