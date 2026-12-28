"""Builds the Vale as a Windows game: python tools/vale/export_windows.py OUT_DIR [--godot PATH] [--work DIR]

Works in a copy (the repository's own project opens the Combat Lab), so nothing in game/ changes but data/build.json.
The copy keeps the folder the earlier builds saved in: they were called "Dark Fantasy The Vale", and a save must survive
the game being called VAELORN. Needs the Windows export template of the same Godot version. See also windows/ (what goes
in the package beside the game).
"""
import argparse
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SAVES = "Godot/app_userdata/Dark Fantasy The Vale"   # under %APPDATA%: where 1dc3b20 and everything before it wrote
PRESET = """[preset.0]
name="Windows"
platform="Windows Desktop"
runnable=true
export_filter="all_resources"
include_filter="*.json"
exclude_filter="tests/*"
export_path=""
script_export_mode=2

[preset.0.options]
binary_format/embed_pck=true
binary_format/architecture="x86_64"
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
codesign/enable=false
application/modify_resources=false
"""


def project(text: str) -> str:
    for key, value in (("run/main_scene", "res://scenes/vale.tscn"), ("config/custom_user_dir_name", SAVES)):
        text, n = re.subn(rf'^{key}=".*"$', f'{key}="{value}"', text, flags=re.M)
        if n != 1:
            sys.exit(f"project.godot: {key} found {n} times")
    return text


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("out", type=pathlib.Path)
    p.add_argument("--godot", default="godot")
    p.add_argument("--work", type=pathlib.Path, default=pathlib.Path("/tmp/vaelorn_export"))
    a = p.parse_args()
    subprocess.run([sys.executable, ROOT / "tools" / "stamp_build.py"], check=True)
    a.work.mkdir(parents=True, exist_ok=True)
    a.out.mkdir(parents=True, exist_ok=True)
    for d in ("src", "assets", "scenes", "data"):
        shutil.rmtree(a.work / d, ignore_errors=True)
        shutil.copytree(ROOT / "game" / d, a.work / d)
    (a.work / "project.godot").write_text(project((ROOT / "game" / "project.godot").read_text()))
    (a.work / "export_presets.cfg").write_text(PRESET)
    exe = (a.out / "VAELORN.exe").resolve()
    exe.unlink(missing_ok=True)
    for args in (["--import"], ["--export-release", "Windows", str(exe)]):
        run = subprocess.run([a.godot, "--headless", "--path", str(a.work), *args], capture_output=True, text=True)
        for line in (run.stdout + run.stderr).splitlines():
            if "SCRIPT ERROR" in line or "Parse Error" in line:
                sys.exit(line)
    if not exe.exists() or exe.stat().st_size < 50_000_000:
        sys.exit("no game came out of it")
    print(exe, exe.stat().st_size)


if __name__ == "__main__":
    main()
