#!/usr/bin/env python3
"""Prepare NOVAOS's Debian-signed Secure Boot chain and seal the live ISO."""
from pathlib import Path
import os
import re
import shutil
import subprocess
import sys
import tempfile

ARGS = "intel_iommu=on iommu.passthrough=0 iommu.strict=1 lockdown=integrity lsm=landlock,lockdown,yama,integrity,apparmor,bpf apparmor=1 security=apparmor"

def run(argv, **kwargs):
    print("+", " ".join(map(str, argv)), flush=True)
    subprocess.run(list(map(str, argv)), check=True, **kwargs)

def prepare(up):
    diag_source = Path(__file__).with_name("novaos-eac-check")
    diag_target = up / "tools/iso/rootfs/usr/local/sbin/novaos-eac-check"
    if not diag_source.is_file():
        raise SystemExit(f"Missing NOVAOS EAC diagnostic source: {diag_source}")
    diag_target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(diag_source, diag_target)
    diag_target.chmod(0o755)

    xorriso_wrapper_source = Path(__file__).with_name("novaos-xorriso.py")
    xorriso_wrapper_target = up / "tools/iso/novaos-xorriso"
    if not xorriso_wrapper_source.is_file():
        raise SystemExit(f"Missing NOVA xorriso wrapper source: {xorriso_wrapper_source}")
    xorriso_wrapper_target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(xorriso_wrapper_source, xorriso_wrapper_target)
    xorriso_wrapper_target.chmod(0o755)

    build = up / "tools/iso/build.sh"
    s = build.read_text(encoding="utf-8")
    replacements = [
        ('PKGS_GRUB="grub-efi-amd64-bin grub-pc-bin"',
         'PKGS_GRUB="grub-efi-amd64-bin grub-efi-amd64-signed shim-signed shim-helpers-amd64-signed grub-pc-bin"'),
        ('gsettings-desktop-schemas xwayland pciutils usbutils"',
         'gsettings-desktop-schemas xwayland pciutils usbutils apparmor"'),
        ('echo "== paquetes"\nin_ch apt-get update -q > "$WORK/apt.log" 2>&1',
         'echo "== paquetes"\nin_ch dpkg --add-architecture i386\nin_ch apt-get update -q > "$WORK/apt.log" 2>&1'),
        ('grub-common grub2-common efibootmgr os-prober $PKGS_GRUB"',
         'grub-common grub2-common efibootmgr os-prober mokutil tpm2-tools $PKGS_GRUB"'),
        ('PKGS_APPS="foot featherpad qt6-wayland chromium firefox-esr"',
         'PKGS_APPS="foot featherpad qt6-wayland chromium firefox-esr steam-installer steam-devices"'),
        ('PKGS_GPU="libgl1-mesa-dri libegl1 libgles2 libgbm1 mesa-vulkan-drivers mesa-utils vulkan-tools glmark2-es2-wayland"',
         'PKGS_GPU="libgl1-mesa-dri libegl1 libgles2 libgbm1 mesa-vulkan-drivers mesa-utils vulkan-tools glmark2-es2-wayland libglx-mesa0:i386 mesa-vulkan-drivers:i386 libgl1-mesa-dri:i386 libvulkan1:i386"'),
        ('# ping without root (in the live system the executable\'s cap_net_raw capability does not survive)',
         '# NOVAOS EAC Linux v2: install diagnostics and lock down kernel mutation before protected games start.\ninstall -D -m 755 tools/iso/rootfs/usr/local/sbin/novaos-eac-check "$CH/usr/local/sbin/novaos-eac-check"\ncat > "$CH/etc/sysctl.d/99-novaos-eac.conf" <<\'EOF_EAC\'\nkernel.kexec_load_disabled = 1\nEOF_EAC\n\n# ping without root (in the live system the executable\'s cap_net_raw capability does not survive)'),
        ('in_ch systemctl enable lordos.service > /dev/null',
         'in_ch systemctl enable apparmor.service > /dev/null 2>&1 || true\nin_ch systemctl enable lordos.service > /dev/null'),
        ('cat > "$IMG/boot/grub/grub.cfg" <<EOF\nset default=0',
         'cat > "$IMG/boot/grub/grub.cfg" <<EOF\nsearch --no-floppy --label NOVAOS_LIVE --set=root\nset default=0'),
        ('insmod all_video\ninsmod gfxterm',
         'if insmod tpm; then true; fi\ninsmod all_video\ninsmod gfxterm'),
        ('boot=live components quiet loglevel=3',
         'boot=live components ' + ARGS + ' quiet loglevel=3'),
        ('boot=live components loglevel=3',
         'boot=live components ' + ARGS + ' loglevel=3'),
    ]
    for old, new in replacements:
        if old not in s:
            raise SystemExit(f"Secure Boot patch point missing in pinned upstream build.sh: {old}")
        s = s.replace(old, new)

    # Match the upstream command by its stable arguments, not by line wrapping
    # or redirection details that can vary between the pinned source snapshots.
    lines = s.splitlines()
    rescue = [i for i, line in enumerate(lines)
              if "grub-mkrescue" in line and '-o "$ISO" "$IMG"' in line]
    if len(rescue) != 1:
        raise SystemExit(f"Expected one grub-mkrescue ISO creation command, found {len(rescue)}")
    i = rescue[0]
    indent = lines[i][:len(lines[i]) - len(lines[i].lstrip())]
    original = lines[i].lstrip()
    prefix = 'NOVA_REAL_XORRISO="$(command -v xorriso)" NOVA_EFI_PATH_FILE="$WORK/novaos-efi-path.txt" '
    if "NOVA_EFI_PATH_FILE=" not in original:
        if "grub-mkrescue --xorriso=" not in original:
            if "grub-mkrescue " not in original:
                raise SystemExit("Unexpected grub-mkrescue command shape; refusing to patch")
            original = original.replace(
                "grub-mkrescue ",
                'grub-mkrescue --xorriso="$ROOT/tools/iso/novaos-xorriso" ',
                1,
            )
        lines[i] = indent + prefix + original
    s = "\n".join(lines) + "\n"
    build.write_text(s, encoding="utf-8")

    # Install the native NOVA Hardware Center and its narrowly scoped root helper.
    repo_root = Path(__file__).resolve().parents[1]
    hardware = repo_root / "desktop/nova-hardware"
    hardware_files = {
        "novaos-hardware-center.py": up / "tools/iso/rootfs/usr/bin/novaos-hardware-center",
        "novaos-driver-manager": up / "tools/iso/rootfs/usr/libexec/novaos-driver-manager",
        "novaos-hwctl": up / "tools/iso/rootfs/usr/libexec/novaos-hwctl",
        "novaos-power-limit.service": up / "tools/iso/rootfs/etc/systemd/system/novaos-power-limit.service",
        "org.novaos.hardware.policy": up / "tools/iso/rootfs/usr/share/polkit-1/actions/org.novaos.hardware.policy",
        "novaos-hardware-center.desktop": up / "tools/iso/rootfs/usr/share/applications/novaos-hardware-center.desktop",
        "zramswap": up / "tools/iso/rootfs/etc/default/zramswap",
    }
    for source_name, target in hardware_files.items():
        source = hardware / source_name
        if not source.is_file():
            raise SystemExit(f"Missing NOVA hardware component: {source}")
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        target.chmod(0o755 if source_name.endswith(".py") or source_name in ("novaos-hwctl", "novaos-driver-manager") else 0o644)

    s = build.read_text(encoding="utf-8")
    hardware_replacements = [
        ('PKGS_BASE="$PKG_KERNEL initramfs-tools',
         'PKGS_BASE="initramfs-tools'),
        ('deb $MIRROR $SUITE main contrib non-free non-free-firmware\n',
         'deb $MIRROR $SUITE main contrib non-free non-free-firmware\ndeb $MIRROR $SUITE-backports main contrib non-free non-free-firmware\n'),
        ('PKGS_APPS="foot featherpad qt6-wayland chromium firefox-esr steam-installer steam-devices"',
         'PKGS_APPS="foot featherpad qt6-wayland chromium firefox-esr steam-installer steam-devices fwupd dmidecode lm-sensors linux-cpupower zram-tools python3-psutil ethtool iw rfkill lshw intel-gpu-tools nvme-cli smartmontools"'),
        ('in_ch apt-get install -y -q --no-install-recommends $PKGS_BASE $PKGS_TOOLS $PKGS_LORDOS $PKGS_FIRMWARE $PKGS_MICROCODE $PKGS_GPU $PKGS_APPS $PKGS_TOOLKITS $PKGS_INSTALLER $PKGS_SPLASH $PKGS_VM $PKGS_SSH \\\n    >> "$WORK/apt.log" 2>&1 || { tail -30 "$WORK/apt.log"; exit 1; }\n',
         'in_ch apt-get install -y -q --no-install-recommends $PKGS_BASE $PKGS_TOOLS $PKGS_LORDOS $PKGS_FIRMWARE $PKGS_MICROCODE $PKGS_GPU $PKGS_APPS $PKGS_TOOLKITS $PKGS_INSTALLER $PKGS_SPLASH $PKGS_VM $PKGS_SSH \\\n    >> "$WORK/apt.log" 2>&1 || { tail -30 "$WORK/apt.log"; exit 1; }\nin_ch apt-get install -y -q --no-install-recommends -t "$SUITE-backports" "$PKG_KERNEL" >> "$WORK/apt.log" 2>&1 || { tail -50 "$WORK/apt.log"; exit 1; }\n'),
        ('cp "$DEB" "$CH/tmp/lordos.deb"\n',
         'cp "$DEB" "$CH/tmp/lordos.deb"\ninstall -D -m 755 tools/iso/rootfs/usr/bin/novaos-hardware-center "$CH/usr/bin/novaos-hardware-center"\ninstall -D -m 755 tools/iso/rootfs/usr/libexec/novaos-hwctl "$CH/usr/libexec/novaos-hwctl"\ninstall -D -m 755 tools/iso/rootfs/usr/libexec/novaos-driver-manager "$CH/usr/libexec/novaos-driver-manager"\ninstall -D -m 644 tools/iso/rootfs/etc/systemd/system/novaos-power-limit.service "$CH/etc/systemd/system/novaos-power-limit.service"\ninstall -D -m 644 tools/iso/rootfs/usr/share/polkit-1/actions/org.novaos.hardware.policy "$CH/usr/share/polkit-1/actions/org.novaos.hardware.policy"\ninstall -D -m 644 tools/iso/rootfs/usr/share/applications/novaos-hardware-center.desktop "$CH/usr/share/applications/novaos-hardware-center.desktop"\ninstall -D -m 644 tools/iso/rootfs/etc/default/zramswap "$CH/etc/default/zramswap"\ninstall -D -m 755 tools/iso/rootfs/usr/local/sbin/novaos-eac-check "$CH/usr/local/sbin/novaos-eac-check"\n'),
        ('in_ch systemctl enable lord-fand.service > /dev/null     # fans by temperature (docs/FANS.md)\n',
         'in_ch systemctl enable lord-fand.service > /dev/null     # fans by temperature (docs/FANS.md)\nin_ch systemctl enable zramswap.service > /dev/null 2>&1 || true\nin_ch systemctl enable novaos-power-limit.service > /dev/null 2>&1 || true\n'),
    ]
    for old, new in hardware_replacements:
        if old not in s:
            raise SystemExit(f"Hardware Center patch point missing in pinned upstream build.sh: {old}")
        s = s.replace(old, new, 1)
    build.write_text(s, encoding="utf-8")

    # The installed system must use Debian's signed GRUB too, not only the Live USB.
    installer = up / "server/src/install/install.c"
    c = installer.read_text(encoding="utf-8")
    c_replacements = [
        ('#define GRUB_EFI_FILE    "grubx64.efi"',
         '#define GRUB_EFI_FILE    "shimx64.efi"\n#define GRUB_EFI_SECURE_BOOT_ARG "--uefi-secure-boot"'),
        ('#define GRUB_EFI_FILE    "grubaa64.efi"',
         '#define GRUB_EFI_FILE    "grubaa64.efi"\n#define GRUB_EFI_SECURE_BOOT_ARG "--no-uefi-secure-boot"'),
        ('GRUB_EFI_TARGET, "--efi-directory=/boot/efi"',
         'GRUB_EFI_TARGET, GRUB_EFI_SECURE_BOOT_ARG, "--efi-directory=/boot/efi"'),
        ('quiet %sloglevel=3',
         'quiet intel_iommu=on iommu.passthrough=0 iommu.strict=1 lockdown=integrity lsm=landlock,lockdown,yama,integrity,apparmor,bpf apparmor=1 security=apparmor %sloglevel=3'),
        ('GRUB_DISTRIBUTOR=LordOS',
         'GRUB_DISTRIBUTOR=NOVAOS'),
    ]
    for old, new in c_replacements:
        if old not in c:
            raise SystemExit(f"Secure Boot patch point missing in pinned installer: {old}")
        c = c.replace(old, new)
    installer.write_text(c, encoding="utf-8")
    print("NOVAOS Secure Boot preparation applied to Live ISO builder and installed-system bootloader.")

def seal(up, work, iso):
    chroot = work / "chroot"
    shim = chroot / "usr/lib/shim/shimx64.efi.signed"
    grub = chroot / "usr/lib/grub/x86_64-efi-signed/grubx64.efi.signed"
    mok = chroot / "usr/lib/shim/mmx64.efi.signed"
    for p in (shim, grub, mok):
        if not p.is_file():
            raise SystemExit(f"Missing Debian-signed EFI binary: {p}")
    for cmd in ("xorriso", "mformat", "mcopy", "mmd", "sbverify"):
        if not shutil.which(cmd):
            raise SystemExit(f"Missing Secure Boot sealing tool: {cmd}")
    version_text = subprocess.run(
        ["xorriso", "-version"], check=True, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT
    ).stdout
    print(version_text, flush=True)
    version_match = re.search(r"xorriso ([0-9]+)\.([0-9]+)\.([0-9]+)(?:\.pl([0-9]+))?", version_text)
    version = tuple(int(part or 0) for part in version_match.groups()) if version_match else ()
    if version < (1, 5, 6, 2):
        raise SystemExit(
            "Secure Boot sealing requires xorriso >= 1.5.6.pl02 "
            "because older versions cannot revoke inherited appended GPT partitions."
        )
    with tempfile.TemporaryDirectory(prefix="novaos-secureboot-") as td:
        td = Path(td)
        # The GRUB xorriso wrapper records the exact in-ISO EFI file used by
        # the El Torito catalog. Do not guess /boot/grub/efi.img: GRUB stages
        # this file at the path named by --efi-boot (normally /efi.img).
        efi_path_file = work / "novaos-efi-path.txt"
        if not efi_path_file.is_file():
            raise SystemExit("Missing NOVA EFI path manifest from the GPT-safe grub-mkrescue wrapper.")
        efi_iso_path = efi_path_file.read_text(encoding="utf-8").strip()
        if not efi_iso_path.startswith("/") or ".." in Path(efi_iso_path).parts:
            raise SystemExit(f"Unsafe El Torito EFI path in manifest: {efi_iso_path!r}")
        print(f"El Torito EFI filesystem path: {efi_iso_path}", flush=True)

        # Preserve the signed EFI binaries, then discard the multi-gigabyte chroot and
        # expanded image tree. xorriso needs room for a second complete ISO while sealing.
        shim_copy, grub_copy, mok_copy = td / "shimx64.efi.signed", td / "grubx64.efi.signed", td / "mmx64.efi.signed"
        shutil.copy2(shim, shim_copy)
        shutil.copy2(grub, grub_copy)
        shutil.copy2(mok, mok_copy)
        shim, grub, mok = shim_copy, grub_copy, mok_copy
        shutil.rmtree(chroot, ignore_errors=True)
        shutil.rmtree(work / "image", ignore_errors=True)
        required_free = iso.stat().st_size + 512 * 1024 * 1024
        available_free = shutil.disk_usage(iso.parent).free
        print(f"Free space before ISO sealing: {available_free} bytes; required: {required_free}.", flush=True)
        if available_free < required_free:
            raise SystemExit("Not enough disk space to rebuild the ISO after removing temporary chroot/image data.")
        efi = td / "efi.img"
        sealed = td / "novaos-secure.iso"
        # The wrapper keeps GRUB's EFI image inside the ISO for El Torito boot,
        # while the GPT partition table points to an appended copy outside the
        # ISO9660 filesystem. Replace both copies with the Debian-signed image.
        print("Creating the signed EFI image for El Torito and appended GPT partition 2.", flush=True)
        # Recreate the El Torito EFI System Partition with enough room for signed Debian loaders.
        with efi.open("wb") as image:
            image.truncate(32 * 1024 * 1024 - 2048)
        # The El Torito image is capped below 32 MiB. Let mtools choose FAT16 for this
        # small UEFI boot volume; forcing FAT32 here can fail its minimum-cluster rule.
        run(["mformat", "-i", efi, "::"])
        for directory in ("::/EFI", "::/EFI/BOOT", "::/EFI/debian"):
            run(["mmd", "-i", efi, directory])
        stub = (
            "search --no-floppy --label NOVAOS_LIVE --set=root\n"
            "set prefix=($root)/boot/grub\n"
            "configfile $prefix/grub.cfg\n"
        )
        cfg = td / "grub.cfg"
        cfg.write_text(stub, encoding="ascii")
        run(["mcopy", "-o", "-i", efi, shim, "::/EFI/BOOT/BOOTX64.EFI"])
        run(["mcopy", "-o", "-i", efi, grub, "::/EFI/BOOT/grubx64.efi"])
        run(["mcopy", "-o", "-i", efi, mok, "::/EFI/BOOT/mmx64.efi"])
        run(["mcopy", "-o", "-i", efi, grub, "::/EFI/debian/grubx64.efi"])
        run(["mcopy", "-o", "-i", efi, cfg, "::/EFI/debian/grub.cfg"])
        run(["mcopy", "-o", "-i", efi, cfg, "::/EFI/BOOT/grub.cfg"])
        for name in ("BOOTX64.EFI", "grubx64.efi"):
            out = td / name
            run(["mcopy", "-i", efi, f"::/EFI/BOOT/{name}", out])
            run(["sbverify", "--list", out])
        # Record the upstream boot map before changing it. This also proves
        # that the El Torito catalog has a separate in-filesystem EFI image.
        run(["xorriso", "-indev", iso, "-report_el_torito", "as_mkisofs"])
        run(["xorriso", "-indev", iso, "-report_system_area", "plain"])
        # UEFI El Torito load size is capped at 33,552,384 bytes by xorriso.
        # Keep El Torito pointed at the in-filesystem copy, but explicitly clear
        # any in-filesystem GPT ESP and append the same signed FAT image as GPT
        # partition 2 after the ISO filesystem. This avoids impossible overlap.
        run(["xorriso", "-indev", iso, "-outdev", sealed,
             "-map", efi, efi_iso_path,
             "-append_partition", "all", "revoke", "-",
             "-boot_image", "any", "replay",
             "-boot_image", "any", "efi_boot_part=",
             "-boot_image", "any", "partition_offset=16",
             "-boot_image", "any", "appended_part_as=gpt",
             "-append_partition", "2", "0xef", efi,
             "-commit"])
        if not sealed.is_file() or sealed.stat().st_size < 100_000_000:
            raise SystemExit("Secure Boot ISO reconstruction produced an invalid image.")
        os.replace(sealed, iso)
    print("NOVAOS UEFI image sealed with Debian shim + Debian-signed GRUB.")

def main():
    if len(sys.argv) < 3:
        raise SystemExit("Usage: enable-novaos-secureboot.py prepare UPSTREAM | seal UPSTREAM WORK ISO")
    mode = sys.argv[1]
    up = Path(sys.argv[2]).resolve()
    if mode == "prepare":
        prepare(up)
    elif mode == "seal" and len(sys.argv) == 5:
        seal(up, Path(sys.argv[3]).resolve(), Path(sys.argv[4]).resolve())
    else:
        raise SystemExit("Invalid arguments.")

if __name__ == "__main__":
    main()
