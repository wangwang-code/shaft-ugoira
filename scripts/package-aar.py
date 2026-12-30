import json
from pathlib import Path
import sys
from zipfile import ZIP_DEFLATED, ZipFile

metadata = json.load(sys.stdin)
version = next(pkg["version"] for pkg in metadata["packages"] if pkg["id"] == metadata["resolve"]["root"])
dist = Path("dist")
dist.mkdir(exist_ok=True)
aar = dist / f"shaft-ugoira-{version}.aar"
temporary = aar.with_suffix(".aar.tmp")
targets = {
    "arm64-v8a": "aarch64-linux-android",
    "x86_64": "x86_64-linux-android",
}

with ZipFile(temporary, "w", compression=ZIP_DEFLATED, compresslevel=9, strict_timestamps=False) as archive:
    archive.write("AndroidManifest.xml")
    archive.write("LICENSE", "META-INF/shaft-ugoira/LICENSE")
    for abi, target in targets.items():
        library = Path(metadata["target_directory"]) / target / "release" / "libshaft_ugoira.so"
        archive.write(library, f"jni/{abi}/{library.name}")
    for package in metadata["packages"]:
        if package["source"] is None:
            continue
        root = Path(package["manifest_path"]).parent
        notices = {path for path in root.iterdir() if path.is_file() and path.name.upper().startswith(
            ("LICENSE", "LICENCE", "COPYING", "NOTICE")
        )}
        if package["license_file"]:
            notices.add(root / package["license_file"])
        for notice in sorted(notices):
            archive.write(notice, f'META-INF/shaft-ugoira/{package["name"]}-{package["version"]}/{notice.name}')

temporary.replace(aar)
print(f"{aar}: {aar.stat().st_size:,} bytes")
