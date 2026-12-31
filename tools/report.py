"""Verify survey provenance, eligibility, distance and minimality. Run from repo root."""
import json
import math
from pathlib import Path

resources = ["iron-ore", "copper-ore", "coal", "stone", "uranium-ore", "crude-oil"]
names = ["железо", "медь", "уголь", "камень", "уран", "нефть"]


def select(doc, key):
    patches = doc["patches"][key]
    assert patches == sorted(patches, key=lambda p: p["d"])
    for p in patches:
        assert abs(math.hypot(p["x"] + .5, p["y"] + .5) - p["d"]) < .001
    oil = key == "crude-oil"
    chosen = []
    if key in resources[:3]:
        chosen.append(max((p for p in patches if p["d"] < doc["S"]), key=lambda p: p["amount"]))
    target = [3, 3, 3, 2, 1, 1][resources.index(key)]
    for p in patches:
        assert p["complete"]
        if p not in chosen and (p["n"] >= 5 if oil else p["amount"] > 1_000_000):
            chosen.append(p)
        if len(chosen) == target:
            return chosen
    raise ValueError(key)


def render():
    lines = ["# Результаты замеров", "",
             "В ячейке указаны тайлы до ближнего края / полный запас. Для нефти после косой черты указано число скважин. B округлён вверх до целого тайла. EDE показан на точном расстоянии.", ""]
    for preset, freq in [("default", 1), ("rail-world", 1/3), ("sparse", .5), ("dense", 2)]:
        lines.extend(["## " + preset, "", "| Сид | B | Причина | EDE | " + " | ".join(names) + " |",
                      "|---|---:|---|---|" + "---|" * 6])
        for seed in [170, 95574, 97369]:
            doc = json.loads(Path(f"tests/data/{preset}-{seed}.json").read_bytes())
            assert doc["seed"] == seed and doc["S"] == 150 and abs(doc["frequency"]-freq) < .001
            assert doc["size"] == (3 if preset == "rail-world" else 1)
            groups = [select(doc, k) for k in resources]
            radii = [max(p["d"] for p in group) for group in groups]
            b = max(radii)
            assert all(d <= math.ceil(b) for d in radii) and any(d > math.ceil(b)-1 for d in radii)
            level = min(10, 1+int(b*9/3000))
            cause = names[radii.index(b)]
            cells = []
            for i, group in enumerate(groups):
                field = "n" if i == 5 else "amount"
                cells.append("<br>".join(f'{p["d"]:.2f} / {p[field]}' for p in group))
            lines.append(f"| {seed} | {math.ceil(b)} | {cause} | {level} ({level*10-10}–{level*10}%) | " +
                         " | ".join(cells) + " |")
        lines.append("")
    Path("docs/actual/results.md").write_text("\n".join(lines), encoding="utf8")


if __name__ == "__main__":
    render()
