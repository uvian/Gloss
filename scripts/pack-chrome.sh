#!/usr/bin/env bash
# Gloss — Package clean Chrome / Edge / Brave MV3 .zip archive
set -euo pipefail

DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$DIR"

python3 - <<'PY'
import json
import zipfile
from pathlib import Path

root = Path(".").resolve()
manifest = json.loads((root / "manifest.json").read_text(encoding="utf-8"))

# Verify pure Chrome / Edge MV3 manifest before packaging
bg = manifest.get("background", {})
if not bg.get("service_worker"):
    raise SystemExit("ERROR: manifest.json is missing background.service_worker for Chrome.")
if "scripts" in bg:
    raise SystemExit("ERROR: Chrome MV3 manifest.json must NOT contain background.scripts.")
if "browser_specific_settings" in manifest:
    raise SystemExit("ERROR: Chrome MV3 manifest.json must NOT contain browser_specific_settings.")

version = manifest.get("version", "0.0.0")
dist_dir = root / "dist"
dist_dir.mkdir(exist_ok=True)
out_path = dist_dir / f"gloss-chrome-v{version}.zip"

manifest_bytes = (json.dumps(manifest, ensure_ascii=False, indent=2) + "\n").encode("utf-8")

include_files = []
if (root / "LICENSE").exists():
    include_files.append(root / "LICENSE")

for folder in ("icons", "src"):
    for p in sorted((root / folder).rglob("*")):
        if p.is_file() and "__pycache__" not in p.parts and not p.name.startswith("."):
            include_files.append(p)

with zipfile.ZipFile(out_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
    zf.writestr("manifest.json", manifest_bytes)
    for p in include_files:
        zf.write(p, p.relative_to(root).as_posix())

size_kb = out_path.stat().st_size / 1024
print(f"Packed {len(include_files) + 1} files -> {out_path.relative_to(root)} ({size_kb:.1f} KB) [Chrome MV3 clean manifest]")
print("")
print("Chrome / Edge / Brave 安装说明:")
print("  1. 解压此 .zip 到任意固定目录（或直接拉取仓库根目录）。")
print("  2. 打开 chrome://extensions（或 edge://extensions）-> 开启「开发者模式」-> 点击「加载已解压的扩展程序」-> 选择解压后的目录即可。")
PY
