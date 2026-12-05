#!/usr/bin/env python3
"""Hooks de «encargos solo con acuse» (DIRECTIVAS, Organización, Titín 04-12-2026).

Dos modos, llamados por Claude Code:
  post-send  PostToolUse de SendMessage: si el envío falla, obliga al agente a reintentar o a avisar a Titín.
  stop       Stop: al cerrar el turno comprueba que
             (a) cada nota nueva en buzon/<PAPEL>/ (salvo COORDINACION) tenga un SendMessage con éxito que la cite;
             (b) cada una esté anotada en buzon/ENCARGOS.md;
             (c) no haya encargos «enviado» de más de 2 h sin acuse (solo en sesiones que llevan el registro).
Si algo falta, devuelve decision=block con el motivo: el agente sigue el turno y lo arregla o se lo dice a Titín.
Solo bloquea una vez por turno (stop_hook_active). Cualquier fallo del propio script deja pasar (exit 0).
"""
import datetime as dt
import json
import os
import re
import subprocess
import sys

NOTA = re.compile(r"buzon/([A-Z][A-Z0-9-]+)/(\d{8}-\d{4}-[A-Za-z0-9._-]+)")
CREA = re.compile(r"git add|\btee\b|\bcp\b|\bmv\b|\bmkdir\b|(?<![0-9&])>\s*['\"]?\S*buzon/")
HEREDOC = re.compile(r"(<<-?\s*['\"]?(\w+)['\"]?[^\n]*\n).*?\n\2(?=\s|$)", re.S)
EXCLUIDOS = {"COORDINACION"}
REGISTRO = re.compile(r"^- (\d{8}-\d{4}) · (.+?) · (\S+) · (enviado|confirmado)\b")
VENTANA_NOTAS = dt.timedelta(hours=24)
PLAZO_ACUSE = dt.timedelta(hours=2)
REPO_LOCAL = "/Users/titin/proyectos/softmac/softmac.git"
DIRECTIVA = "DIRECTIVAS, «Encargos a otros agentes: solo cuentan con acuse» (Titín, 04-12)"


def ahora():
    return dt.datetime.now(dt.timezone.utc)


def fecha(s):
    return dt.datetime.strptime(s, "%Y%m%d-%H%M").replace(tzinfo=dt.timezone.utc)


def exito(respuesta):
    texto = respuesta if isinstance(respuesta, str) else json.dumps(respuesta, ensure_ascii=False)
    return '"success":true' in texto.replace(" ", "").replace('\\"', '"')


def post_send(entrada):
    resp = entrada.get("tool_response")
    if exito(resp):
        return 0
    destino = (entrada.get("tool_input") or {}).get("to", "?")
    texto = resp if isinstance(resp, str) else json.dumps(resp, ensure_ascii=False)
    sys.stderr.write(
        f"{DIRECTIVA}: el envío a «{destino}» ha FALLADO ({texto[:300]}). "
        "Haz ListAgents y reintenta UNA vez con el nombre exacto (o su [ref]). Si sigue fallando, díselo a Titín "
        "EN ESTE TURNO con el texto listo para pegar. No lo des por encargado ni lo dejes solo en el buzón.\n"
    )
    return 2


def leer_transcripcion(ruta):
    usos, resultados = [], {}
    try:
        with open(ruta, encoding="utf-8") as f:
            for linea in f:
                try:
                    d = json.loads(linea)
                except ValueError:
                    continue
                contenido = (d.get("message") or {}).get("content")
                if not isinstance(contenido, list):
                    continue
                for x in contenido:
                    if not isinstance(x, dict):
                        continue
                    if x.get("type") == "tool_use":
                        usos.append(x)
                    elif x.get("type") == "tool_result":
                        resultados[x.get("tool_use_id")] = x.get("content")
    except OSError:
        pass
    return usos, resultados


def notas_creadas(usos):
    notas, toca_buzon = {}, False
    for u in usos:
        entrada = u.get("input") or {}
        nombre = u.get("name")
        textos = []
        if nombre in ("Write", "Edit", "MultiEdit"):
            textos = [entrada.get("file_path", "")]
        elif nombre == "Bash":
            # El cuerpo de un heredoc es el texto de la nota, no una nota creada: se quita antes de buscar rutas.
            cmd = HEREDOC.sub(r"\1", entrada.get("command", ""))
            if "buzon" in cmd:
                toca_buzon = True
            if CREA.search(cmd):
                textos = [cmd]
        for t in textos:
            if "buzon/" in t:
                toca_buzon = True
            for papel, nota in NOTA.findall(t):
                if papel in EXCLUIDOS:
                    continue
                try:
                    if ahora() - fecha(nota[:13]) > VENTANA_NOTAS:
                        continue
                except ValueError:
                    continue
                notas[nota] = papel
    return notas, toca_buzon


def mensajes_enviados(usos, resultados):
    return [
        (u.get("input") or {}).get("message", "")
        for u in usos
        if u.get("name") == "SendMessage" and exito(resultados.get(u.get("id")))
    ]


def repo():
    for r in (os.environ.get("CLAUDE_PROJECT_DIR", ""), REPO_LOCAL):
        if r and subprocess.run(["git", "-C", r, "remote", "get-url", "origin"], capture_output=True,
                                text=True, timeout=10).stdout.strip().endswith("softmac.git"):
            return r
    return None


def leer_registro():
    r = repo()
    if not r:
        return None
    try:
        subprocess.run(["git", "-C", r, "fetch", "-q", "origin", "buzon"], capture_output=True, timeout=20)
        out = subprocess.run(["git", "-C", r, "show", "origin/buzon:buzon/ENCARGOS.md"],
                             capture_output=True, text=True, timeout=10)
    except (OSError, subprocess.SubprocessError):
        return None
    return out.stdout if out.returncode == 0 else ""


def stop(entrada):
    if entrada.get("stop_hook_active"):
        return 0
    usos, resultados = leer_transcripcion(entrada.get("transcript_path", ""))
    notas, toca_buzon = notas_creadas(usos)
    if not toca_buzon:
        return 0
    enviados = mensajes_enviados(usos, resultados)
    lleva_registro = any("ENCARGOS.md" in json.dumps(u.get("input") or {}, ensure_ascii=False) for u in usos)
    problemas = []

    sin_mensaje = [f"buzon/{p}/{n}" for n, p in sorted(notas.items()) if not any(n in m for m in enviados)]
    if sin_mensaje:
        problemas.append("Notas en el buzón sin un SendMessage con éxito que las cite por su nombre (escríbele al "
                         "agente directamente, nombrando la nota): " + "; ".join(sin_mensaje))

    registro = leer_registro() if (notas or lleva_registro) else None
    if registro is not None:
        no_anotadas = [f"buzon/{p}/{n}" for n, p in sorted(notas.items()) if n not in registro]
        if no_anotadas:
            problemas.append("Encargos sin línea en buzon/ENCARGOS.md (rama buzon): " + "; ".join(no_anotadas))
        if lleva_registro or notas:
            vencidos = []
            for linea in registro.splitlines():
                m = REGISTRO.match(linea)
                if m and m.group(4) == "enviado":
                    try:
                        if ahora() - fecha(m.group(1)) > PLAZO_ACUSE:
                            vencidos.append(f"{m.group(2)} · {m.group(3)} (desde {m.group(1)} UTC)")
                    except ValueError:
                        pass
            if vencidos:
                problemas.append("Encargos sin acuse desde hace más de 2 h: dile a Titín en este turno quién no "
                                 "contesta y a qué; si ya ha contestado, márcalo «confirmado» en ENCARGOS.md: "
                                 + "; ".join(vencidos))
    if not problemas:
        return 0
    print(json.dumps({"decision": "block", "reason": f"{DIRECTIVA}. " + " | ".join(problemas)},
                     ensure_ascii=False))
    return 0


def main():
    try:
        entrada = json.load(sys.stdin)
    except ValueError:
        return 0
    modo = sys.argv[1] if len(sys.argv) > 1 else ""
    try:
        if modo == "post-send":
            return post_send(entrada)
        if modo == "stop":
            return stop(entrada)
    except Exception as e:  # el hook nunca debe romper la sesión
        sys.stderr.write(f"encargos.py: {e}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
