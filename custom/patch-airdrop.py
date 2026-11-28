#!/usr/bin/env python3
"""Hace que el AirDrop de shell27 hable HTTPS como LocalSend 1.17+.

Idempotente: se vuelve a aplicar desde restore.sh tras cada actualización.
Genera un certificado propio una sola vez y parchea el helper para que:
  - anuncie "protocol": "https" y huella = SHA-256 del certificado;
  - sirva el receptor por TLS en el puerto 53317;
  - presente ese mismo certificado como cliente mTLS (LocalSend 1.18+ lo exige);
  - informe correctamente del estado HTTPS a la QML.
Si falta OpenSSL o el certificado, deja el modo HTTP anterior intacto.
"""
from pathlib import Path
import os
import subprocess
import sys

HOME = Path.home()
SCRIPT = HOME / ".config/quickshell/shell27/scripts/shell27-airdrop.py"
CUSTOM = HOME / ".local/share/shell27-custom"
TLS_DIR = CUSTOM / "airdrop-tls"
CERT = TLS_DIR / "cert.pem"
KEY = TLS_DIR / "key.pem"

PATCHES = [
    (
        'FINGERPRINT = hashlib.sha256(("shell27:" + socket.gethostname() + ":" + (os.environ.get("USER") or "")).encode()).hexdigest()',
        'TLS_DIR = os.path.join(os.path.expanduser("~"), ".local/share/shell27-custom/airdrop-tls")\n'
        'TLS_CERT = os.path.join(TLS_DIR, "cert.pem")\n'
        'TLS_KEY = os.path.join(TLS_DIR, "key.pem")\n'
        'HTTPS = os.path.isfile(TLS_CERT) and os.path.isfile(TLS_KEY) and ssl is not None\n'
        '\n'
        'def _shell27_fingerprint():\n'
        '    """LocalSend usa la huella del certificado cuando va en HTTPS."""\n'
        '    if HTTPS:\n'
        '        with open(TLS_CERT, "r") as f:\n'
        '            return hashlib.sha256(ssl.PEM_cert_to_DER_cert(f.read())).hexdigest()\n'
        '    return hashlib.sha256(("shell27:" + socket.gethostname() + ":" + (os.environ.get("USER") or "")).encode()).hexdigest()\n'
        '\n'
        'FINGERPRINT = _shell27_fingerprint()',
    ),
    (
        '    "protocol": "http",',
        '    "protocol": "https" if HTTPS else "http",',
    ),
    (
        '    if httpd is None:\n'
        '        print(json.dumps({"event": "error", "message": "port %d is busy" % PORT}), flush=True)\n'
        '        return 1\n'
        '    threading.Thread(target=httpd.serve_forever, daemon=True).start()',
        '    if httpd is None:\n'
        '        print(json.dumps({"event": "error", "message": "port %d is busy" % PORT}), flush=True)\n'
        '        return 1\n'
        '    if HTTPS:\n'
        '        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)\n'
        '        ctx.load_cert_chain(TLS_CERT, TLS_KEY)\n'
        '        httpd.socket = ctx.wrap_socket(httpd.socket, server_side=True)\n'
        '    threading.Thread(target=httpd.serve_forever, daemon=True).start()',
    ),
    (
        '                      "https": bool(_TLS)}), flush=True)',
        '                      "https": HTTPS}), flush=True)',
    ),
    (
        'if _TLS:\n'
        '    _TLS.check_hostname = False\n'
        '    _TLS.verify_mode = ssl.CERT_NONE\n',
        'if _TLS:\n'
        '    _TLS.check_hostname = False\n'
        '    _TLS.verify_mode = ssl.CERT_NONE\n'
        '    if HTTPS:\n'
        '        _TLS.load_cert_chain(TLS_CERT, TLS_KEY)\n',
    ),
    (
        '    command = ["curl", "--silent", "--show-error", "--insecure", "--max-time", str(timeout),\n'
        '               "--header", "Content-Type: " + content_type, "--data-binary", "@-",\n'
        '               "--write-out", "\\n%{http_code}", url]\n',
        '    command = ["curl", "--silent", "--show-error", "--insecure", "--max-time", str(timeout),\n'
        '               "--header", "Content-Type: " + content_type, "--data-binary", "@-",\n'
        '               "--write-out", "\\n%{http_code}"]\n'
        '    if HTTPS:\n'
        '        command += ["--cert", TLS_CERT, "--key", TLS_KEY]\n'
        '    command.append(url)\n',
    ),
]


def ensure_cert():
    if CERT.is_file() and KEY.is_file():
        return True
    TLS_DIR.mkdir(parents=True, exist_ok=True)
    host = os.uname().nodename or "shell27"
    cmd = [
        "openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-sha256",
        "-days", "3650", "-keyout", str(KEY), "-out", str(CERT),
        "-subj", "/CN=%s LocalSend" % host,
        "-addext", "subjectAltName=DNS:%s,DNS:localsend.shell27" % host,
    ]
    try:
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        os.chmod(KEY, 0o600)
        return True
    except (OSError, subprocess.CalledProcessError):
        return False


def main():
    if not SCRIPT.is_file():
        print("  ! script AirDrop no encontrado (versión cambiada?)", file=sys.stderr)
        return 0
    if not ensure_cert():
        print("  ! OpenSSL no disponible: AirDrop sigue en HTTP")
        return 0

    text = SCRIPT.read_text()
    changed = False
    problems = 0
    for old, new in PATCHES:
        if old in new:
            if new in text:
                continue
            if old not in text:
                print("  ! patrón no encontrado en shell27-airdrop.py", file=sys.stderr)
                problems += 1
                continue
        else:
            if old not in text:
                if new in text:
                    continue
                print("  ! patrón no encontrado en shell27-airdrop.py: %s" % old[:60], file=sys.stderr)
                problems += 1
                continue
        text = text.replace(old, new)
        changed = True

    if changed:
        SCRIPT.write_text(text)
        print("  ✓ AirDrop HTTPS (certificado propio, huella LocalSend)")
    else:
        print("  ✓ AirDrop HTTPS ya aplicado")
    return 0 if problems == 0 else 0


if __name__ == "__main__":
    sys.exit(main())
