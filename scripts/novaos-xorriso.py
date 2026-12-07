#!/usr/bin/env python3
"""Rewrite grub-mkrescue's xorriso call so the EFI ESP is appended after the ISO."""
from pathlib import Path
from typing import NoReturn
import os
import shutil
import sys


def fail(message: str) -> NoReturn:
    print(f"novaos-xorriso: {message}", file=sys.stderr, flush=True)
    raise SystemExit(1)


def main() -> None:
    real = os.environ.get("NOVA_REAL_XORRISO") or shutil.which("xorriso")
    if not real:
        fail("NOVA_REAL_XORRISO is unset and xorriso was not found")

    args = sys.argv[1:]
    # grub-mkrescue first probes the selected binary with "-as mkisofs -help".
    # Leave that probe untouched; only rewrite the invocation that actually writes.
    if "-o" not in args:
        os.execv(real, [real, *args])

    efi_option = next((i for i, arg in enumerate(args[:-1])
                       if arg in ("--efi-boot", "-e")), None)
    if efi_option is None:
        fail("grub-mkrescue passed no --efi-boot/-e image; refusing to build an ISO without UEFI")
    efi_rel = args[efi_option + 1]
    if not efi_rel or efi_rel.startswith("--"):
        fail(f"invalid EFI boot image argument: {efi_rel!r}")

    # GRUB describes the in-filesystem EFI image as a GPT partition too.
    # That overlaps the ISO9660 filesystem by design. Remove only that pair;
    # the El Torito --efi-boot/-e entry remains for optical UEFI boot.
    filtered: list[str] = []
    i = 0
    while i < len(args):
        if args[i] == "-efi-boot-part":
            if i + 1 >= len(args) or args[i + 1] != "--efi-boot-image":
                fail("unexpected -efi-boot-part arguments; refusing to guess")
            i += 2
            continue
        filtered.append(args[i])
        i += 1

    rel = efi_rel.lstrip("/")
    matches: list[Path] = []
    for arg in filtered:
        candidate_dir = Path(arg)
        if not candidate_dir.is_dir():
            continue
        candidate = candidate_dir / rel
        if candidate.is_file():
            matches.append(candidate.resolve())

    if len(matches) != 1:
        fail(f"expected exactly one staged copy of {efi_rel!r}; found {len(matches)}")

    manifest = os.environ.get("NOVA_EFI_PATH_FILE")
    if not manifest:
        fail("NOVA_EFI_PATH_FILE is unset; the Secure Boot sealer could not identify the El Torito image")
    manifest_path = Path(manifest)
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    iso_path = "/" + rel
    manifest_path.write_text(iso_path + "\n", encoding="utf-8")

    # Native xorriso settings must precede "-as mkisofs"; -append_partition
    # is an mkisofs-emulation option and therefore belongs at the tail.
    rewritten = [
        "-boot_image", "any", "partition_offset=16",
        "-boot_image", "any", "appended_part_as=gpt",
        *filtered,
        "-append_partition", "2", "0xef", str(matches[0]),
    ]
    os.execv(real, [real, *rewritten])


if __name__ == "__main__":
    main()
