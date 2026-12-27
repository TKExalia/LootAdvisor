"""Run the CI scripts in fresh Lua 5.1 states and check the addon payload."""
from io import BytesIO
from pathlib import Path
import re
from zipfile import ZipFile

from lupa.lua51 import LuaRuntime


def check_package():
    toc = Path("LootAdvisor.toc")
    manifest = toc.read_text(encoding="utf-8")
    version = re.search(r"(?m)^## Version: (\S+)$", manifest)[1]
    core = Path("Core.lua").read_text(encoding="utf-8")
    changes = Path("CHANGELOG.md").read_text(encoding="utf-8")
    if (f'LA.VERSION = "{version}"' not in core or
            re.search(r"(?m)^## (\d+\.\d+\.\d+)\b", changes)[1] != version):
        raise SystemExit("Version mismatch in TOC, Core or latest changelog entry")

    modules = [s.strip() for s in manifest.splitlines()
               if s.strip() and not s.lstrip().startswith("#")]
    if sorted(modules) != sorted(p.name for p in Path(".").glob("*.lua")):
        raise SystemExit("Check TOC entries against root Lua files")

    payload = [toc.name, *modules, "LICENSE"]
    data = BytesIO()
    with ZipFile(data, "w") as archive:
        for name in payload:
            archive.write(name, "LootAdvisor/" + name)
    with ZipFile(data) as archive:
        for name in payload:
            if archive.read("LootAdvisor/" + name) != Path(name).read_bytes():
                raise SystemExit(f"ZIP mismatch in {name}")
    print(f"PASS LootAdvisor {version} package smoke test")


if __name__ == "__main__":
    workflow = Path(".github/workflows/test.yml").read_text(encoding="utf-8")
    scripts = re.findall(r"(?m)^ +lua5\.1 (tests/[\w.-]+\.lua) *$", workflow)
    if not scripts or sorted(scripts) != sorted(p.as_posix() for p in Path("tests").glob("*.lua")):
        raise SystemExit("Check CI commands against tests/*.lua before running")
    for script in scripts:
        print("Running", script, flush=True)
        LuaRuntime(encoding=None).eval(b"dofile")(script.encode())
    check_package()
