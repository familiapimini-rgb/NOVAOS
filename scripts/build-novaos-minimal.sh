#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
VERSION="2.0.0"
SUITE="trixie"
WORK="/var/tmp/novaos-minimal"
CH="$WORK/chroot"
IMG="$WORK/image"
DEST="$ROOT/output"
ISO="$WORK/NOVAOS-$VERSION-amd64.iso"
MAX_ISO_BYTES=3500000000

if (( EUID != 0 )); then
  echo "Run this builder as root." >&2
  exit 2
fi

for tool in debootstrap chroot mksquashfs grub-mkrescue xorriso mformat mmd mcopy sbverify; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Missing build tool: $tool" >&2
    exit 3
  }
done

mkdir -p "$WORK" "$DEST"
FREE_KB="$(df -Pk "$WORK" | awk 'NR==2 {print $4}')"
if [[ -z "$FREE_KB" ]] || (( FREE_KB < 6291456 )); then
  echo "At least 6 GiB free space is required for NOVAOS build and ISO." >&2
  exit 4
fi

rm -rf "$CH" "$IMG" "$ISO"
mkdir -p "$IMG/live" "$IMG/boot/grub"

cleanup_mounts() {
  set +e
  for path in "$CH/dev/pts" "$CH/dev" "$CH/proc" "$CH/sys"; do
    mountpoint -q "$path" && umount -lf "$path"
  done
}
trap cleanup_mounts EXIT

echo "== NOVAOS $VERSION: Debian Trixie minbase, labwc and Waybar"
test -s /usr/share/keyrings/debian-archive-keyring.gpg || {
  echo "Missing Debian archive signing keyring on the build host." >&2
  exit 5
}
debootstrap --arch=amd64 --variant=minbase \
  --keyring=/usr/share/keyrings/debian-archive-keyring.gpg \
  --components=main,contrib,non-free,non-free-firmware \
  --include=ca-certificates,apt,gnupg,locales,systemd-sysv,udev,kmod \
  "$SUITE" "$CH" https://deb.debian.org/debian

cat > "$CH/etc/apt/sources.list" <<'EOF'
deb https://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb https://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
deb https://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware
deb https://deb.debian.org/debian trixie-backports main contrib non-free non-free-firmware
EOF

cat > "$CH/usr/sbin/policy-rc.d" <<'EOF'
#!/bin/sh
exit 101
EOF
chmod 0755 "$CH/usr/sbin/policy-rc.d"

mount --bind /dev "$CH/dev"
mount --bind /dev/pts "$CH/dev/pts"
mount -t proc proc "$CH/proc"
mount -t sysfs sysfs "$CH/sys"

echo "== Debian signed kernel, Secure Boot chain, minimal Wayland session and gaming libraries"
chroot "$CH" dpkg --add-architecture i386
chroot "$CH" apt-get update
chroot "$CH" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  systemd-sysv systemd-timesyncd udev kmod dbus dbus-user-session sudo locales tzdata \
  live-boot live-config live-config-systemd initramfs-tools \
  intel-microcode \
  grub-common grub2-common grub-pc-bin grub-efi-amd64-bin grub-efi-amd64-signed \
  shim-signed shim-helpers-amd64-signed mokutil efibootmgr tpm2-tools \
  labwc waybar wofi foot pcmanfm xwayland swaybg swayidle swaylock \
  greetd tuigreet mako-notifier lxqt-policykit \
  network-manager network-manager-gnome wpasupplicant wireless-regdb iw rfkill \
  pipewire pipewire-pulse pipewire-alsa wireplumber alsa-utils alsa-ucm-conf alsa-topology-conf libspa-0.2-bluetooth \
  xdg-utils xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk \
  udisks2 gvfs gvfs-backends polkitd pavucontrol \
  firefox-esr steam-installer steam-devices gamemode \
  libgl1-mesa-dri mesa-vulkan-drivers libvulkan1 mesa-va-drivers intel-media-va-driver \
  libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386 libvulkan1:i386 \
  firmware-linux-free firmware-misc-nonfree firmware-intel-graphics firmware-mediatek \
  firmware-sof-signed \
  apparmor apparmor-utils bluez procps sbsigntool \
  calamares calamares-settings-debian \
  fwupd dmidecode lm-sensors linux-cpupower zram-tools nvme-cli smartmontools wget \
  pciutils usbutils lshw ethtool python3-gi python3-psutil python3-gi-cairo gir1.2-gtk-3.0 gir1.2-gtk-4.0 \
  fonts-dejavu-core fonts-noto-core fonts-noto-color-emoji

echo "== Install signed Debian backports kernel and current MT7902 firmware"
chroot "$CH" apt-get install -y --no-install-recommends -t trixie-backports \
  linux-image-amd64 firmware-mediatek firmware-intel-graphics firmware-intel-sound firmware-misc-nonfree

rm -f "$CH/usr/sbin/policy-rc.d"

echo "== Create the dedicated greetd account and the live user"
if ! chroot "$CH" getent passwd greeter >/dev/null 2>&1; then
  chroot "$CH" useradd --system --create-home --home-dir /var/lib/greetd --shell /usr/sbin/nologin greeter
fi
chroot "$CH" install -d -o greeter -g greeter -m 0750 /var/lib/greetd
chroot "$CH" useradd -m -s /bin/bash nova
for group in sudo audio video plugdev netdev input; do
  chroot "$CH" getent group "$group" >/dev/null 2>&1 || chroot "$CH" groupadd "$group"
  chroot "$CH" usermod -aG "$group" nova
done
printf 'nova:nova\n' | chroot "$CH" chpasswd
printf '%s\n' 'nova ALL=(ALL:ALL) ALL' > "$CH/etc/sudoers.d/90-nova-live"
chmod 0440 "$CH/etc/sudoers.d/90-nova-live"

echo "NOVAOS" > "$CH/etc/hostname"
cat > "$CH/etc/hosts" <<'EOF'
127.0.0.1 localhost
127.0.1.1 novaos
::1 localhost ip6-localhost ip6-loopback
EOF
printf 'en_US.UTF-8 UTF-8\nes_CO.UTF-8 UTF-8\n' > "$CH/etc/locale.gen"
chroot "$CH" locale-gen
printf 'LANG=es_CO.UTF-8\n' > "$CH/etc/default/locale"
ln -sf /usr/share/zoneinfo/America/Bogota "$CH/etc/localtime"
echo "America/Bogota" > "$CH/etc/timezone"

cat > "$CH/etc/os-release" <<EOF
PRETTY_NAME="NOVAOS $VERSION (Debian 13 Trixie)"
NAME="NOVAOS"
VERSION_ID="$VERSION"
VERSION="$VERSION"
VERSION_CODENAME="minimal-flow"
ID=debian
ID_LIKE=debian
HOME_URL="https://github.com/familiapimini-rgb/NOVAOS"
SUPPORT_URL="https://github.com/familiapimini-rgb/NOVAOS/issues"
BUG_REPORT_URL="https://github.com/familiapimini-rgb/NOVAOS/issues"
EOF
printf 'NOVAOS_VERSION=%s\nNOVAOS_CODENAME=minimal-flow\n' "$VERSION" > "$CH/etc/novaos-release"

mkdir -p "$CH/etc/default/grub.d" "$CH/etc/sysctl.d"
cat > "$CH/etc/default/grub.d/60-novaos-eac.cfg" <<'EOF'
GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT intel_iommu=on iommu.passthrough=0 lockdown=integrity sysctl.kernel.kexec_load_disabled=1 lsm=landlock,lockdown,yama,integrity,apparmor,bpf apparmor=1 module.sig_enforce=1"
EOF
cat > "$CH/etc/sysctl.d/99-novaos-eac.conf" <<'EOF'
kernel.kexec_load_disabled = 1
EOF
cat > "$CH/etc/default/zramswap" <<'EOF'
ALGO=zstd
PERCENT=25
EOF

echo "== NOVAOS desktop assets and Hardware Center"
mkdir -p "$CH/etc/greetd" "$CH/etc/novaos" "$CH/home/nova/.config/labwc"
install -m 0644 "$ROOT/desktop/nova-minimal/waybar.jsonc" "$CH/etc/novaos/waybar.jsonc"
install -m 0644 "$ROOT/desktop/nova-minimal/waybar.css" "$CH/etc/novaos/waybar.css"
install -m 0644 "$ROOT/desktop/nova-minimal/labwc-rc.xml" "$CH/home/nova/.config/labwc/rc.xml"
install -m 0755 "$ROOT/desktop/nova-minimal/labwc-autostart" "$CH/home/nova/.config/labwc/autostart"
install -m 0644 "$ROOT/desktop/nova-minimal/greetd.toml" "$CH/etc/greetd/config.toml"
install -m 0755 "$ROOT/scripts/novaos-eac-check" "$CH/usr/local/sbin/novaos-eac-check"

install -D -m 0755 "$ROOT/desktop/nova-hardware/novaos-hardware-center.py" "$CH/usr/bin/novaos-hardware-center"
install -D -m 0755 "$ROOT/desktop/nova-hardware/novaos-driver-manager" "$CH/usr/libexec/novaos-driver-manager"
install -D -m 0755 "$ROOT/desktop/nova-hardware/novaos-hwctl" "$CH/usr/libexec/novaos-hwctl"
install -D -m 0755 "$ROOT/desktop/nova-hardware/novaos-asus-bios" "$CH/usr/libexec/novaos-asus-bios"
install -D -m 0755 "$ROOT/desktop/nova-hardware/novaos-epic-setup" "$CH/usr/bin/novaos-epic-setup"
install -D -m 0644 "$ROOT/desktop/nova-hardware/novaos-driver-update.service" "$CH/etc/systemd/system/novaos-driver-update.service"
install -D -m 0644 "$ROOT/desktop/nova-hardware/novaos-driver-update.timer" "$CH/etc/systemd/system/novaos-driver-update.timer"
install -D -m 0644 "$ROOT/desktop/nova-hardware/novaos-power-limit.service" "$CH/usr/lib/systemd/system/novaos-power-limit.service"
install -D -m 0644 "$ROOT/desktop/nova-hardware/org.novaos.hardware.policy" "$CH/usr/share/polkit-1/actions/org.novaos.hardware.policy"
install -D -m 0644 "$ROOT/desktop/nova-hardware/novaos-hardware-center.desktop" "$CH/usr/share/applications/novaos-hardware-center.desktop"

cat > "$CH/usr/share/applications/novaos-eac-check.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=NOVAOS Gaming Security Check
Comment=Check Secure Boot, TPM 2.0, IOMMU, measured boot and kernel integrity
Exec=foot -e sudo /usr/local/sbin/novaos-eac-check
Icon=security-high
Terminal=false
Categories=System;Game;
EOF
cat > "$CH/usr/share/applications/novaos-epic-launcher.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Epic Games Launcher
Comment=Open the official Epic Games Linux preview launcher page
Exec=foot -e novaos-epic-setup
Icon=applications-games
Terminal=false
Categories=Game;
EOF

chown -R 1000:1000 "$CH/home/nova"
chmod 0755 "$CH/home/nova/.config/labwc/autostart"

echo "== Enable only the essential system services"
chroot "$CH" systemctl enable greetd.service NetworkManager.service systemd-timesyncd.service zramswap.service apparmor.service novaos-driver-update.timer
chroot "$CH" systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service
chroot "$CH" systemctl disable bluetooth.service 2>/dev/null || true
chroot "$CH" apt-get clean
rm -rf "$CH/var/lib/apt/lists/"* "$CH/var/cache/apt/archives/"*
find "$CH/var/log" -type f -exec truncate -s 0 {} +
find "$CH" -type d -name __pycache__ -prune -exec rm -rf {} +

echo "== Verify the Debian kernel signature and prepare the live boot files"
KERNEL="$(find "$CH/boot" -maxdepth 1 -type f -name 'vmlinuz-*' | sort -V | tail -1)"
[[ -s "$KERNEL" ]] || { echo "Missing installed Linux kernel." >&2; exit 10; }
KVER="$(basename "$KERNEL" | sed 's/^vmlinuz-//')"
INITRD="$CH/boot/initrd.img-$KVER"
[[ -s "$INITRD" ]] || { echo "Missing initrd for kernel $KVER." >&2; exit 10; }
KCFG="$CH/boot/config-$KVER"
[[ -s "$KCFG" ]] || { echo "Missing kernel config for $KVER; cannot prove EAC prerequisites." >&2; exit 10; }
for required_config in CONFIG_SECURITY=y CONFIG_SECURITY_LOCKDOWN_LSM=y CONFIG_BPF=y CONFIG_BPF_SYSCALL=y CONFIG_BPF_LSM=y CONFIG_IOMMU_SUPPORT=y CONFIG_INTEL_IOMMU=y; do
  grep -Fxq "$required_config" "$KCFG" || {
    echo "Kernel $KVER lacks required EAC capability: $required_config" >&2
    exit 10
  }
done
for tpm_config in CONFIG_TCG_TPM CONFIG_TCG_TIS CONFIG_TCG_CRB; do
  grep -Eq "^${tpm_config}=(y|m)$" "$KCFG" || { echo "Kernel $KVER lacks TPM support: $tpm_config" >&2; exit 10; }
done
sbverify --list "$KERNEL"
install -m 0644 "$KERNEL" "$IMG/live/vmlinuz"
install -m 0644 "$INITRD" "$IMG/live/initrd.img"

cat > "$IMG/boot/grub/grub.cfg" <<'EOF'
search --no-floppy --label NOVAOS_LIVE --set=root
set default=0
set timeout=8
if insmod tpm; then true; fi
insmod all_video
insmod gfxterm
insmod png
terminal_output gfxterm
set gfxmode=auto
set gfxpayload=keep

# Explicit live-media path avoids relying on live-boot's autodetection defaults.
menuentry "NOVAOS 2.0.0 — Live / Gaming" {
    linux /live/vmlinuz boot=live components live-media-path=/live live-media-timeout=30 username=nova hostname=novaos-live intel_iommu=on iommu.passthrough=0 lockdown=integrity sysctl.kernel.kexec_load_disabled=1 lsm=landlock,lockdown,yama,integrity,apparmor,bpf apparmor=1 module.sig_enforce=1
    initrd /live/initrd.img
}

# Recovery path: verbose boot and basic graphics mode for diagnosing black screens.
menuentry "NOVAOS — Recovery / verbose boot (safe graphics)" {
    linux /live/vmlinuz boot=live components live-media-path=/live live-media-timeout=60 username=nova hostname=novaos-recovery nomodeset debug=1 ignore_loglevel loglevel=7 systemd.log_level=debug systemd.log_target=console intel_iommu=on iommu.passthrough=0 lockdown=integrity sysctl.kernel.kexec_load_disabled=1 lsm=landlock,lockdown,yama,integrity,apparmor,bpf apparmor=1 module.sig_enforce=1
    initrd /live/initrd.img
}
EOF

echo "== Unmount host pseudo-filesystems before compressing the live system"
cleanup_mounts
for mount_path in "$CH/dev/pts" "$CH/dev" "$CH/proc" "$CH/sys"; do
  if mountpoint -q "$mount_path"; then
    echo "Pseudo-filesystem is still mounted inside chroot: $mount_path" >&2
    exit 9
  fi
done

echo "== Build compressed Debian live filesystem"
mksquashfs "$CH" "$IMG/live/filesystem.squashfs" -comp xz -Xbcj x86 -b 1M -noappend -quiet

echo "== Build signed EFI image before creating the ISO"
SIGNED_EFI="$WORK/novaos-signed-efi.img"
python3 "$ROOT/scripts/make-novaos-efi.py" "$CH" "$SIGNED_EFI"
chmod 0755 "$ROOT/scripts/novaos-xorriso.py"

echo "== Create BIOS + UEFI hybrid ISO with an appended GPT EFI partition"
NOVA_REAL_XORRISO="$(command -v xorriso)" \
NOVA_SIGNED_EFI_SOURCE="$SIGNED_EFI" \
NOVA_EFI_PATH_FILE="$WORK/novaos-efi-path.txt" \
  grub-mkrescue --xorriso="$ROOT/scripts/novaos-xorriso.py" \
    -o "$ISO" "$IMG" -- -volid NOVAOS_LIVE > "$WORK/grub-mkrescue.log" 2>&1 || {
      tail -100 "$WORK/grub-mkrescue.log" >&2
      exit 11
    }

[[ -s "$ISO" ]] || { echo "grub-mkrescue did not create the ISO." >&2; exit 12; }
SIZE="$(stat -c '%s' "$ISO")"
(( SIZE <= MAX_ISO_BYTES )) || {
  echo "ISO is $SIZE bytes, over the USB size limit of $MAX_ISO_BYTES bytes." >&2
  exit 13
}
install -m 0644 "$ISO" "$DEST/NOVAOS-$VERSION-amd64.iso"
(
  cd "$DEST"
  sha256sum "NOVAOS-$VERSION-amd64.iso" > "NOVAOS-$VERSION-amd64.iso.sha256"
)
echo "NOVAOS $VERSION ISO created: $DEST/NOVAOS-$VERSION-amd64.iso ($SIZE bytes)"
cat "$DEST/NOVAOS-$VERSION-amd64.iso.sha256"
