"""Build only the shipping files and verify a byte-for-byte round trip."""
import json
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
src = root / "mod"
info = json.loads((src / "info.json").read_bytes())
name = info["name"] + "_" + info["version"]
out = root / "dist" / (name + ".zip")
out.parent.mkdir(exist_ok=True)
files = ["info.json", "changelog.txt", "LICENSE-EDE.txt", "control.lua", "settings.lua",
         "curve.lua", "data-final-fixes.lua", "locale/en/geo.cfg", "locale/ru/geo.cfg"]
assert sorted(files) == sorted(f.relative_to(src).as_posix() for f in src.rglob("*") if f.is_file())
with zipfile.ZipFile(out, "w") as z:
    for path in files:
        entry = zipfile.ZipInfo(name + "/" + path, (2026, 12, 31, 0, 0, 0))
        entry.create_system = 3
        entry.external_attr = 0o100644 << 16
        z.writestr(entry, (src / path).read_bytes().replace(b"\r\n", b"\n"), zipfile.ZIP_DEFLATED)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None and len(z.namelist()) == len(files)
    for path in files:
        assert z.read(name + "/" + path) == (src / path).read_bytes().replace(b"\r\n", b"\n")
print(out)
