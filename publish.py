"""Upload a single known Roblox place using official Open Cloud API."""
import json
import os
import re
import secrets
import sys
import time
import urllib.error
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

BASE = "https://apis.roblox.com/assets/v1/"
PLACE = Path(__file__).with_name("test-place.rbxl")

class RejectRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None

OPENER = urllib.request.build_opener(RejectRedirect)
def request(key, path, method="GET", body=None, content_type=None):
    headers = {"x-api-key":key, "Accept":"application/json"}
    if content_type:
        headers["Content-Type"] = content_type
    req = urllib.request.Request(BASE+path, data=body, headers=headers, method=method)
    try:
        with OPENER.open(req, timeout=30) as resp:
            return json.load(resp)
    except urllib.error.HTTPError as exc:
        # Avoid printing service-provided bodies or credentials.
        raise RuntimeError(f"Roblox respondeu HTTP {exc.code}.") from None
    except urllib.error.URLError:
        raise RuntimeError("Falha de rede ao acessar Open Cloud.") from None

def multipart(place_id, published, file):
    boundary = "RobloxDev"+secrets.token_hex(24)
    data = json.dumps({"assetId":place_id, "assetType":"Place", "published":published})
    return (
       f"--{boundary}\r\nContent-Disposition: form-data; name=\"request\"\r\n\r\n{data}\r\n"
       f"--{boundary}\r\nContent-Disposition: form-data; name=\"fileContent\"; filename=\"test-place.rbxl\"\r\nContent-Type: application/octet-stream\r\n\r\n"
    ).encode() + file + f"\r\n--{boundary}--\r\n".encode(), f"multipart/form-data; boundary={boundary}"

def upload(place_id, key, mode, send=request, sleep=time.sleep):
    if not re.fullmatch(r"[1-9][0-9]{0,19}", place_id):
        raise ValueError("Configure ROBLOX_PLACE_ID com o ID numérico do mapa de teste.")
    if not key or not key.strip():
        raise ValueError("Configure o segredo ROBLOX_API_KEY no GitHub.")
    if mode not in ("save","publish"):
        raise ValueError("Modo inválido.")
    content = PLACE.read_bytes()
    if not content.startswith(b"<roblox!\x89\xff\r\n\x1a\n"):
        raise ValueError("Arquivo Roblox binário inválido.")
    desired = mode == "publish"
    body, ct = multipart(int(place_id), desired, content)
    res = send(key, f"assets/{place_id}", "PATCH", body, ct)
    op = res.get("path", "")
    if not re.fullmatch(r"operations/[A-Za-z0-9_-]+", op):
        raise RuntimeError("A API não retornou um identificador de operação válido.")
    print("Upload recebido. Aguardando verificação...")
    for _ in range(30):
        result = send(key, op)
        if result.get("done") is True:
            if result.get("error") is not None:
                err = result["error"]
                code = err.get("code","?") if isinstance(err,dict) else "?"
                raise RuntimeError(f"Falha de processamento Roblox (código {code}).")
            asset = result.get("response") or {}
            if asset.get("path") != f"assets/{place_id}" or asset.get("isPublished") is not desired:
                raise RuntimeError("Retorno não confirma o mapa e o modo solicitados.")
            revision = str(asset.get("revisionId",""))
            if not re.fullmatch(r"[0-9]+",revision):
                raise RuntimeError("A revisão não foi confirmada.")
            print(f"Sucesso! Revisão {revision} — modo {mode}.")
            return revision
        sleep(4)
    raise RuntimeError("Operação ainda pendente; verifique no Creator Dashboard antes de repetir.")

if __name__ == "__main__":
    try:
        if os.environ.get("UPLOAD_MODE")=="publish" and os.environ.get("ROBLOX_PLACE_ID")!="10786556639":
            raise ValueError("O destino configurado não é o mapa de teste autorizado.")
        upload(os.environ.get("ROBLOX_PLACE_ID",""), os.environ.get("ROBLOX_API_KEY",""), os.environ.get("UPLOAD_MODE","save"))
    except (RuntimeError, ValueError, OSError, ET.ParseError) as exc:
        print(f"Erro: {exc}", file=sys.stderr)
        sys.exit(1)
