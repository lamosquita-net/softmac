#!/usr/bin/env python3
"""Recolector SMTP de pruebas para FlySync: escucha solo en 127.0.0.1, acepta cualquier correo y lo
escribe en la salida (asunto y cuerpo, ya decodificados). No reenvía nada: ningún correo sale del equipo.
Uso: python3 -I buzon_smtp.py [puerto]   (por omisión, 2525)
"""
import email
import email.policy
import socket
import sys
import threading


def atender(con):
    f = con.makefile("rb")
    def decir(linea):
        con.sendall(linea.encode() + b"\r\n")
    decir("220 buzon-prueba")
    datos = None
    while True:
        linea = f.readline()
        if not linea:
            return
        orden = linea.decode("latin-1").strip()
        o = orden.upper()
        if datos is not None:
            if orden == ".":
                mostrar(b"".join(datos))
                datos = None
                decir("250 ok")
            else:
                datos.append(linea[1:] if linea.startswith(b"..") else linea)
            continue
        if o.startswith(("HELO", "EHLO")):
            decir("250 buzon-prueba")
        elif o.startswith(("MAIL", "RCPT", "RSET", "NOOP")):
            decir("250 ok")
        elif o == "DATA":
            datos = []
            decir("354 adelante")
        elif o == "QUIT":
            decir("221 adios")
            return
        else:
            decir("502 no")


def mostrar(crudo):
    m = email.message_from_bytes(crudo, policy=email.policy.default)
    cuerpo = m.get_body(("plain",))
    texto = cuerpo.get_content() if cuerpo else ""
    print("=" * 60, flush=True)
    print("Para:   ", m["To"], flush=True)
    print("Asunto: ", m["Subject"], flush=True)
    print(texto.strip(), flush=True)


def main():
    puerto = int(sys.argv[1]) if len(sys.argv) > 1 else 2525
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(("127.0.0.1", puerto))
    s.listen()
    print(f"buzón de prueba en 127.0.0.1:{puerto}", flush=True)
    while True:
        con, _ = s.accept()
        threading.Thread(target=lambda c=con: (atender(c), c.close()), daemon=True).start()


if __name__ == "__main__":
    main()
