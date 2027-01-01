"""Install the pinned, official Rojo Linux release and verify its SHA-256."""
import hashlib
import io
import json
import re
import urllib.request
import zipfile
from pathlib import Path
VERSION = "7.8.1"
BASE = "https://api.github.com/repos/rojo-rbx/rojo/releases/tags/v"
URL_PREFIX = f"https://github.com/rojo-rbx/rojo/releases/download/v{VERSION}/"
out = Path(__file__).parent / ".tools" / "rojo"

def get(url):
    request = urllib.request.Request(url, headers={"User-Agent":"roblox-dev-build"})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()

metadata = json.loads(get(BASE + VERSION))
matches = [a for a in metadata["assets"] if re.search(r"linux-(?:x86_64|amd64)\.zip$", a["name"])]
if len(matches) != 1:
    raise RuntimeError("Release oficial não contém um ZIP Linux x86_64 único.")
asset = matches[0]
url = asset["browser_download_url"]
if not url.startswith(URL_PREFIX):
    raise RuntimeError("URL inesperada.")
digest = asset.get("digest", "")
if not re.fullmatch(r"sha256:[0-9a-f]{64}", digest):
    raise RuntimeError("Digest SHA-256 não disponível.")
data = get(url)
if "sha256:" + hashlib.sha256(data).hexdigest() != digest:
    raise RuntimeError("Checksum incorreto.")
with zipfile.ZipFile(io.BytesIO(data)) as archive:
    entries = [name for name in archive.namelist() if name.rsplit("/", 1)[-1] == "rojo"]
    if len(entries) != 1:
        raise RuntimeError("Binário Rojo não encontrado.")
    out.parent.mkdir(exist_ok=True)
    out.write_bytes(archive.read(entries[0]))
    out.chmod(0o755)
print("Rojo oficial verificado.")
