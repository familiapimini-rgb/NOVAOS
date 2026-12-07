#!/usr/bin/env python3
"""Create a Debian-signed Secure Boot EFI System Partition."""
from pathlib import Path
import shutil
import subprocess
import sys

EFI_SIZE = 32 * 1024 * 1024 - 2048

def run(args):
    print("+", " ".join(map(str, args)), flush=True)
    subprocess.run(list(map(str, args)), check=True)

def main():
    if len(sys.argv) != 3:
        raise SystemExit("Usage: make-novaos-efi.py CHROOT OUTPUT")
    root = Path(sys.argv[1]).resolve()
    output = Path(sys.argv[2]).resolve()
    binaries = {
        "shim": root / "usr/lib/shim/shimx64.efi.signed",
        "grub": root / "usr/lib/grub/x86_64-efi-signed/grubx64.efi.signed",
        "mok": root / "usr/lib/shim/mmx64.efi.signed",
    }
    for name, path in binaries.items():
        if not path.is_file():
            raise SystemExit(f"Missing Debian-signed {name}: {path}")
    for tool in ("mformat", "mmd", "mcopy", "sbverify"):
        if shutil.which(tool) is None:
            raise SystemExit(f"Missing tool: {tool}")

    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("wb") as stream:
        stream.truncate(EFI_SIZE)
    run(["mformat", "-i", output, "::"])
    for folder in ("::/EFI", "::/EFI/BOOT", "::/EFI/debian"):
        run(["mmd", "-i", output, folder])

    cfg = output.with_suffix(".cfg")
    cfg.write_text(
        "search --no-floppy --label NOVAOS_LIVE --set=root\n"
        "set prefix=($root)/boot/grub\n"
        "configfile $prefix/grub.cfg\n",
        encoding="ascii",
    )
    contents = {
        binaries["shim"]: ("::/EFI/BOOT/BOOTX64.EFI",),
        binaries["grub"]: ("::/EFI/BOOT/grubx64.efi", "::/EFI/debian/grubx64.efi"),
        binaries["mok"]: ("::/EFI/BOOT/mmx64.efi",),
        cfg: ("::/EFI/BOOT/grub.cfg", "::/EFI/debian/grub.cfg"),
    }
    for source, targets in contents.items():
        for target in targets:
            run(["mcopy", "-o", "-i", output, source, target])

    for name in ("BOOTX64.EFI", "grubx64.efi", "mmx64.efi"):
        extracted = output.with_name(name)
        run(["mcopy", "-i", output, f"::/EFI/BOOT/{name}", extracted])
        run(["sbverify", "--list", extracted])
        extracted.unlink(missing_ok=True)
    cfg.unlink(missing_ok=True)
    print(f"Signed EFI image ready: {output} ({output.stat().st_size} bytes)", flush=True)

if __name__ == "__main__":
    main()
