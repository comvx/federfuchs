"""Optional NSIS packaging for the complete win-x64 folder, on Windows or Unix."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

TOOLS = Path(__file__).resolve().parent
WINDOWS = TOOLS.parent
DEFAULT_SOURCE = WINDOWS / "artifacts" / "Federfuchs-win-x64"
DEFAULT_OUTPUT = WINDOWS.parent / "Downloads" / "Federfuchs-Windows-x64.exe"


def literal(path):
    """Use only literal paths, including in the deletion list."""
    text = str(path)
    if any(ch in text for ch in '"$*?\n\r'):
        raise ValueError(f"Unsupported character in NSIS path: {text!r}")
    return text


def manifests(source):
    install, remove = [], []
    folders = set()
    names = set()
    for file in sorted(source.rglob("*")):
        if file.is_symlink() or getattr(file, "is_junction", lambda: False)():
            raise ValueError(f"Linked content in package: {file}")
        if not file.is_file() or file.name == ".DS_Store" or file.name.startswith("._"):
            continue
        relative = file.relative_to(source)
        if os.name != "nt" and "\\" in str(relative):
            raise ValueError(f"Unexpected backslash in file name: {file}")
        winpath = literal(relative).replace("/", "\\")
        key = winpath.casefold()
        if key == "uninstall.exe" or key in names:
            raise ValueError(f"Conflicting package file: {relative}")
        names.add(key)
        folders.update(parent for parent in relative.parents if parent != Path("."))
        folder = str(relative.parent).replace("/", "\\")
        destination = "$INSTDIR" if folder == "." else "$INSTDIR\\" + folder
        install.append(f'SetOutPath "{destination}"')
        install.append(f'File "{literal(file)}"')
        remove.append(f'Delete "$INSTDIR\\{winpath}"')
    for folder in sorted(folders, key=lambda p: (-len(p.parts), str(p))):
        winpath = str(folder).replace("/", "\\")
        remove.append(f'RMDir "$INSTDIR\\{winpath}"')
    return install, remove


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--makensis", default=shutil.which("makensis"))
    args = parser.parse_args()
    if not args.makensis:
        parser.error("makensis not found. Add NSIS 3 to PATH or use --makensis.")
    source, output = args.source.resolve(), args.output.resolve()
    if source in output.parents:
        parser.error("The output file must be outside the source folder.")
    for entry in ("Federfuchs.exe", "Assets/Art/Studio.ffart", "BrowserExtension/Host/Federfuchs.BrowserHost.exe"):
        if not (source / entry).is_file():
            parser.error(f"Missing {source / entry}. Run the Windows source build first.")
    install, remove = manifests(source)
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as temporary:
        folder = Path(temporary)
        staged = folder / "Federfuchs-Windows-x64.exe"
        options = {"FF_OUTPUT": staged, "FF_ICON": WINDOWS / "Federfuchs/Assets/AppIcon.ico"}
        for key, lines in (("FF_INSTALL_LIST", install), ("FF_REMOVE_LIST", remove)):
            manifest = folder / (key + ".nsh")
            manifest.write_text("\n".join(lines) + "\n", encoding="utf-8-sig")
            options[key] = manifest
        flag = "/" if os.name == "nt" else "-"
        subprocess.run([args.makensis, flag + "V2",
                        *(f"{flag}D{k}={literal(v)}" for k, v in options.items()),
                        str(TOOLS / "installer.nsi")], check=True)
        staged.replace(output)
    print(f"{output} ({output.stat().st_size / 1048576:.1f} MiB)")


if __name__ == "__main__":
    main()
