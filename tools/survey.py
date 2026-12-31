"""Optional, CPU-intensive. Run all 12 base-only measurements sequentially."""
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

from report import resources, select

repo = Path(__file__).resolve().parents[1]
game = Path(os.environ["FACTORIO_ROOT"]).resolve()
exe = game / ("bin/x64/factorio.exe" if os.name == "nt" else "bin/x64/factorio")
assert json.loads((game / "data/base/info.json").read_bytes())["version"] == "2.1.28"
out = repo / ".lab" / "survey"
out.mkdir(exist_ok=True, parents=True)
with tempfile.TemporaryDirectory(prefix="geo-survey-") as temp:
    lab = Path(temp)
    cfg = lab / "config.ini"
    cfg.write_text(f"[path]\nread-data={game / 'data'}\nwrite-data={lab}\n[general]\nmax-threads=4\n",
                   encoding="utf8")
    mods = lab / "mods"
    shutil.copytree(repo / "tests/survey", mods / "survey")
    names = ["base", "survey", "space-age", "quality", "elevated-rails", "recycler"]
    (mods / "mod-list.json").write_text(json.dumps({"mods": [
        {"name": k, "enabled": k in ("base", "survey")} for k in names]}))
    lua = mods / "survey/control.lua"
    original = lua.read_text(encoding="utf8")
    for preset in ["default", "rail-world", "sparse", "dense"]:
        args = ["--preset", preset]
        if preset in ("sparse", "dense"):
            freq = .5 if preset == "sparse" else 2
            controls = {r: dict(frequency=freq, size=1, richness=1) for r in resources}
            config = lab / "map.json"
            config.write_text(json.dumps({"autoplace_controls": controls}))
            args = ["--map-gen-settings", config]
            lua.write_text(original.replace('(freq<0.5 and "rail-world" or "default")',
                                            json.dumps(preset)), encoding="utf8")
        for seed in [170, 95574, 97369]:
            key = f"{preset}-{seed}"
            result = subprocess.run([exe, "-c", cfg, "--mod-directory", mods, "--create",
                                     lab / (key + ".zip"), "--map-gen-seed", str(seed)] + args,
                                    cwd=lab, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                    timeout=240, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
            if result.returncode:
                raise RuntimeError(result.stdout[-1500:])
            file = key + ".json"
            src = lab / "script-output" / file
            shutil.copy2(src, out / file)
            a = json.loads(src.read_bytes())
            b = json.loads((repo / "tests/data" / file).read_bytes())
            for r in resources:
                assert select(a, r) == select(b, r), (key, r)
            print(key, "PASS", flush=True)
