#!/usr/bin/env python3
"""Make the GRUB hybrid ISO use one non-overlapping appended GPT ESP."""
from pathlib import Path
import os
import shutil
import sys

def fail(message):
    print(f"novaos-xorriso: {message}", file=sys.stderr, flush=True)
    raise SystemExit(1)

def main():
    real = os.environ.get("NOVA_REAL_XORRISO") or shutil.which("xorriso")
    if not real:
        fail("xorriso executable not found")
    args = sys.argv[1:]

    # Keep grub-mkrescue capability probes untouched.
    if "-o" not in args:
        os.execv(real, [real, *args])

    efi_index = next(
        (i for i, value in enumerate(args[:-1]) if value in ("--efi-boot", "-e")),
        None,
    )
    if efi_index is None:
        fail("no --efi-boot argument; refusing an ISO without UEFI")
    efi_relative = args[efi_index + 1]
    if not efi_relative or efi_relative.startswith("--"):
        fail("invalid EFI boot image path")

    # Remove only the in-filesystem ESP partition declaration; retain El Torito.
    filtered = []
    found_embedded_esp = False
    i = 0
    while i < len(args):
        if args[i] == "-efi-boot-part":
            if i + 1 >= len(args) or args[i + 1] != "--efi-boot-image":
                fail("unexpected -efi-boot-part arguments")
            found_embedded_esp = True
            i += 2
            continue
        filtered.append(args[i])
        i += 1
    if not found_embedded_esp:
        fail("GRUB did not provide the expected embedded ESP declaration")

    relative = efi_relative.lstrip("/")
    matches = []
    for value in filtered:
        directory = Path(value)
        if directory.is_dir():
            candidate = directory / relative
            if candidate.is_file():
                matches.append(candidate.resolve())
    if len(matches) != 1:
        fail(f"expected one staged EFI image, found {len(matches)}")

    signed_source = os.environ.get("NOVA_SIGNED_EFI_SOURCE")
    if not signed_source or not Path(signed_source).is_file():
        fail("signed EFI image source is missing")
    signed_source = Path(signed_source).resolve()
    if signed_source.stat().st_size != 32 * 1024 * 1024 - 2048:
        fail("signed EFI image has the wrong size")
    shutil.copyfile(signed_source, matches[0])

    manifest = os.environ.get("NOVA_EFI_PATH_FILE")
    if not manifest:
        fail("EFI path manifest location is missing")
    manifest_path = Path(manifest)
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text("/" + relative + "\n", encoding="utf-8")

    # Native settings precede -as mkisofs; appended partition is the last emulation option.
    rewritten = [
        "-boot_image", "any", "partition_offset=16",
        "-boot_image", "any", "appended_part_as=gpt",
        *filtered,
        "-append_partition", "2", "C12A7328-F81F-11D2-BA4B-00A0C93EC93B", str(matches[0]),
    ]
    print("Building ISO with Debian-signed EFI and separate GPT ESP", flush=True)
    os.execv(real, [real, *rewritten])

if __name__ == "__main__":
    main()
