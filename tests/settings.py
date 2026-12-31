"""Run the settings test in a temporary base-only profile with a test-only setter."""
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

repo = Path(__file__).resolve().parents[1]
game = Path(os.environ["FACTORIO_ROOT"]).resolve()
with tempfile.TemporaryDirectory(prefix="geo-settings-") as temp:
    lab = Path(temp)
    mods = lab / "mods"
    shutil.copytree(repo / "mod", mods / "geo-evolution")
    shutil.copytree(repo / "tests/geo-test", mods / "geo-test")
    with (mods / "geo-evolution/control.lua").open("ab") as stream:
        stream.write(b"\n" + (repo / "tests/settings-writer.lua").read_bytes())
    enabled = ["base", "geo-evolution", "geo-test"]
    names = enabled + ["quality", "space-age", "elevated-rails", "recycler"]
    (mods / "mod-list.json").write_text(json.dumps({"mods": [
        {"name": key, "enabled": key in enabled} for key in names]}))
    cfg = lab / "config.ini"
    cfg.write_text(f"[path]\nread-data={game / 'data'}\nwrite-data={lab}\n", encoding="utf8")
    exe = game / ("bin/x64/factorio.exe" if os.name == "nt" else "bin/x64/factorio")
    world = lab / "test.zip"
    for args in [["--create", world, "--map-gen-seed", "45128"],
                 ["--benchmark", world, "--benchmark-ticks", "3601"]]:
        result = subprocess.run([exe, "-c", cfg, "--mod-directory", mods] + args,
                                cwd=lab, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                timeout=120, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        output = result.stdout.decode("utf8", errors="replace")
        if result.returncode:
            raise RuntimeError(output[-1500:])
        print(*[line for line in output.splitlines() if "GEO " in line], sep="\n")
    assert "GEO settings PASS" in output and "GEO PASS" in output
