#!/usr/bin/env bash
set -Eeuo pipefail
ISO="${1:?Usage: $0 path/to/NOVAOS.iso}"
[[ -s "$ISO" ]] || { echo "ISO not found: $ISO" >&2; exit 2; }

for tool in file xorriso unsquashfs lsinitramfs sha256sum grep awk mcopy sbverify sgdisk dd cmp; do
  command -v "$tool" >/dev/null 2>&1 || { echo "Missing QA tool: $tool" >&2; exit 3; }
done

file "$ISO" | grep -q 'ISO 9660'
REPORT="$(xorriso -indev "$ISO" -report_el_torito plain 2>&1)"
printf '%s\n' "$REPORT"
printf '%s\n' "$REPORT" | grep -Eqi 'BIOS'
printf '%s\n' "$REPORT" | grep -Eqi 'UEFI'

GPT_REPORT="$(sgdisk -v "$ISO" 2>&1)" || { printf '%s\n' "$GPT_REPORT" >&2; exit 10; }
printf '%s\n' "$GPT_REPORT"
if printf '%s\n' "$GPT_REPORT" | grep -Eqi 'overlap|CRC mismatch|invalid GPT|corrupt'; then
  echo "GPT contains overlapping or corrupt partitions." >&2
  exit 10
fi
ESP_REPORT=""
ESP_INDEX=""
for partition in {1..8}; do
  candidate="$(sgdisk -i "$partition" "$ISO" 2>/dev/null || true)"
  if printf '%s\n' "$candidate" | grep -Eqi 'C12A7328-F81F-11D2-BA4B-00A0C93EC93B|EF00|EFI system partition'; then
    ESP_REPORT="$candidate"
    ESP_INDEX="$partition"
    break
  fi
done
[[ -n "$ESP_INDEX" ]] || { echo "No EFI System Partition found in GPT entries 1..8." >&2; exit 11; }
echo "EFI System Partition found at GPT entry $ESP_INDEX."
printf '%s\n' "$ESP_REPORT"

EFI_INDEX="$(printf '%s\n' "$REPORT" | awk '$1=="El" && $2=="Torito" && $3=="boot" && $4=="img" && $7=="UEFI" {print $6; exit}')"
[[ -n "$EFI_INDEX" ]] || { echo "UEFI El Torito boot image index not found." >&2; exit 12; }
EFI_PATH="$(printf '%s\n' "$REPORT" | awk -v n="$EFI_INDEX" '$1=="El" && $2=="Torito" && $3=="img" && $4=="path" && $6==n {print $7; exit}')"
[[ -n "$EFI_PATH" ]] || { echo "UEFI El Torito image path not found." >&2; exit 12; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
xorriso -osirrox on -indev "$ISO" -extract "$EFI_PATH" "$TMP/efi-eltorito.img" >/dev/null 2>&1
[[ -s "$TMP/efi-eltorito.img" ]] || { echo "Could not extract El Torito EFI image." >&2; exit 13; }
mcopy -i "$TMP/efi-eltorito.img" ::/EFI/BOOT/BOOTX64.EFI "$TMP/BOOTX64.EFI"
mcopy -i "$TMP/efi-eltorito.img" ::/EFI/BOOT/grubx64.efi "$TMP/grubx64.efi"
mcopy -i "$TMP/efi-eltorito.img" ::/EFI/BOOT/mmx64.efi "$TMP/mmx64.efi"
sbverify --list "$TMP/BOOTX64.EFI" >/dev/null
sbverify --list "$TMP/grubx64.efi" >/dev/null
sbverify --list "$TMP/mmx64.efi" >/dev/null

ESP_FIRST="$(printf '%s\n' "$ESP_REPORT" | awk -F: '/First sector:/ {sub(/^[[:space:]]+/, "", $2); split($2,a,/[[:space:]]+/); print a[1]; exit}')"
ESP_LAST="$(printf '%s\n' "$ESP_REPORT" | awk -F: '/Last sector:/ {sub(/^[[:space:]]+/, "", $2); split($2,a,/[[:space:]]+/); print a[1]; exit}')"
[[ "$ESP_FIRST" =~ ^[0-9]+$ && "$ESP_LAST" =~ ^[0-9]+$ && "$ESP_LAST" -ge "$ESP_FIRST" ]] || { echo "Could not parse EFI partition bounds." >&2; exit 14; }
ESP_SECTORS=$((ESP_LAST - ESP_FIRST + 1))
dd if="$ISO" of="$TMP/efi-gpt.img" bs=512 skip="$ESP_FIRST" count="$ESP_SECTORS" status=none
cmp "$TMP/efi-eltorito.img" "$TMP/efi-gpt.img" >/dev/null || { echo "GPT ESP does not match El Torito EFI image." >&2; exit 14; }

xorriso -osirrox on -indev "$ISO" -extract /live/vmlinuz "$TMP/vmlinuz" >/dev/null 2>&1
sbverify --list "$TMP/vmlinuz" >/dev/null
xorriso -osirrox on -indev "$ISO" -extract /live/initrd.img "$TMP/initrd.img" >/dev/null 2>&1
[[ -s "$TMP/initrd.img" ]] || { echo "Missing or empty live/initrd.img." >&2; exit 15; }
INITRD_LIST="$(lsinitramfs "$TMP/initrd.img")"
printf '%s\n' "$INITRD_LIST" | grep -Eq '^scripts/live
[[ -s "$TMP/filesystem.squashfs" ]] || { echo "Missing live/filesystem.squashfs." >&2; exit 15; }
unsquashfs -s "$TMP/filesystem.squashfs" >/dev/null
unsquashfs -ll "$TMP/filesystem.squashfs" > "$TMP/tree.txt"
xorriso -osirrox on -indev "$ISO" -extract /boot/grub/grub.cfg "$TMP/grub.cfg" >/dev/null 2>&1

required=(
  "usr/bin/labwc" "usr/bin/waybar" "usr/bin/wofi" "usr/bin/foot" "usr/bin/pcmanfm"
  "usr/bin/firefox-esr" "usr/bin/novaos-hardware-center" "usr/libexec/novaos-driver-manager"
  "usr/libexec/novaos-hwctl" "usr/libexec/novaos-asus-bios" "usr/bin/novaos-epic-setup"
  "etc/systemd/system/novaos-driver-update.service" "etc/systemd/system/novaos-driver-update.timer"
  "usr/lib/systemd/system/novaos-power-limit.service" "usr/local/sbin/novaos-eac-check"
  "usr/lib/firmware/mediatek/WIFI_MT7902_patch_mcu_1_1_hdr.bin"
  "usr/lib/firmware/mediatek/WIFI_RAM_CODE_MT7902_1.bin"
  "usr/lib/firmware/mediatek/BT_RAM_CODE_MT7902_1_1_hdr.bin"
  "live/vmlinuz" "live/initrd.img"
  "etc/greetd/config.toml" "etc/novaos/waybar.jsonc" "etc/novaos/waybar.css"
  "etc/default/grub.d/60-novaos-eac.cfg" "etc/sysctl.d/99-novaos-eac.conf"
  "etc/os-release" "etc/novaos-release"
)
for path in "${required[@]}"; do
  grep -Fq "$path" "$TMP/tree.txt" || { echo "Missing from live filesystem: $path" >&2; exit 16; }
done

# Never pipe unsquashfs into grep -q: grep exits early and pipefail reports a
# false failure when unsquashfs receives SIGPIPE. Extract metadata first.
for metadata in etc/os-release etc/novaos-release etc/passwd; do
  unsquashfs -cat "$TMP/filesystem.squashfs" "$metadata" > "$TMP/${metadata//\//_}"
done
grep -Fq 'PRETTY_NAME="NOVAOS 2.0.0' "$TMP/etc_os-release"
grep -Fq 'NOVAOS_VERSION=2.0.0' "$TMP/etc_novaos-release"
grep -Eq '^greeter:[^:]*:[0-9]+:[0-9]+:.*:/var/lib/greetd:/usr/sbin/nologin' "$TMP/etc_passwd"
grep -Eq '^nova:[^:]*:1000:1000:' "$TMP/etc_passwd"

grep -Fq 'live-media-path=/live' "$TMP/grub.cfg"
grep -Fq 'NOVAOS — Recovery / verbose boot (safe graphics)' "$TMP/grub.cfg"
grep -Fq 'nomodeset debug=1 ignore_loglevel loglevel=7' "$TMP/grub.cfg"
grep -Fq 'intel_iommu=on' "$TMP/grub.cfg"
grep -Fq 'iommu.passthrough=0' "$TMP/grub.cfg"
grep -Fq 'lockdown=integrity' "$TMP/grub.cfg"
grep -Fq 'sysctl.kernel.kexec_load_disabled=1' "$TMP/grub.cfg"
grep -Fq 'lsm=landlock,lockdown,yama,integrity,apparmor,bpf' "$TMP/grub.cfg"
grep -Fq 'insmod tpm' "$TMP/grub.cfg"

unsquashfs -cat "$TMP/filesystem.squashfs" var/lib/dpkg/status > "$TMP/dpkg-status"
# Verify the packaged kernel was built with all EAC Linux v2 prerequisites.
KERNEL_CONFIG="$(grep -E 'boot/config-[0-9]' "$TMP/tree.txt" | sort -V | tail -1 | sed 's#^.*/boot/##')"
[[ -n "$KERNEL_CONFIG" ]] || { echo "Missing packaged kernel config." >&2; exit 17; }
unsquashfs -cat "$TMP/filesystem.squashfs" "boot/$KERNEL_CONFIG" > "$TMP/kernel-config"
for required_config in CONFIG_SECURITY=y CONFIG_SECURITY_LOCKDOWN_LSM=y CONFIG_BPF=y CONFIG_BPF_SYSCALL=y CONFIG_BPF_LSM=y CONFIG_IOMMU_SUPPORT=y CONFIG_INTEL_IOMMU=y; do
  grep -Fxq "$required_config" "$TMP/kernel-config" || {
    echo "Kernel is missing EAC capability: $required_config" >&2
    exit 17
  }
done
has_package() {
  local package="$1" architecture="$2"
  awk -v p="$package" -v a="$architecture" '
    BEGIN { RS=""; FS="\n" }
    {
      match_p=0; match_a=0
      for (i=1; i<=NF; i++) {
        if ($i == "Package: " p) match_p=1
        if ($i == "Architecture: " a) match_a=1
      }
      if (match_p && match_a) found=1
    }
    END { exit !found }
  ' "$TMP/dpkg-status"
}
for package in linux-image-amd64 shim-signed grub-efi-amd64-signed greetd tuigreet labwc waybar steam-installer calamares apparmor sbsigntool procps pipewire-alsa wireplumber gir1.2-gtk-4.0; do
  has_package "$package" amd64 || { echo "Missing installed package: $package:amd64" >&2; exit 17; }
done
# Debian packages steam-devices is Architecture: all, not amd64.
has_package steam-devices all || { echo "Missing installed package: steam-devices:all" >&2; exit 17; }
for package in firmware-mediatek firmware-sof-signed firmware-intel-sound alsa-ucm-conf alsa-topology-conf; do
  has_package "$package" all || { echo "Missing firmware/audio package: $package:all" >&2; exit 17; }
done
awk 'BEGIN { RS=""; FS="\\n" } {
  package=0; installed=0; version=0
  for (i=1; i<=NF; i++) {
    if ($i == "Package: linux-image-amd64") package=1
    if ($i == "Status: install ok installed") installed=1
    if ($i ~ /^Version: 7\./) version=1
  }
  if (package && installed && version) found=1
} END { exit !found }' "$TMP/dpkg-status" || {
  echo "Installed Debian kernel is not the signed 7.x backports line required by the MT7902 profile." >&2
  exit 17
}
for package in libvulkan1 libgl1-mesa-dri mesa-vulkan-drivers; do
  has_package "$package" i386 || { echo "Missing 32-bit gaming library: $package:i386" >&2; exit 18; }
done

for legacy in usr/bin/openbox usr/bin/plank usr/bin/picom usr/bin/gnome-shell usr/bin/kwin_x11 usr/bin/xfce4-session usr/bin/lord-server; do
  if grep -Fq "$legacy" "$TMP/tree.txt"; then
    echo "Legacy or heavier desktop component found: $legacy" >&2
    exit 19
  fi
done

sha256sum "$ISO"
echo "NOVAOS MINIMAL ISO QA: PASS"
echo "BIOS + UEFI + Debian shim/GRUB/kernel signatures + GPT ESP: PASS"
echo "Live kernel + initramfs + live-boot discovery + explicit media path + verbose recovery: PASS"
echo "EAC Linux v2 flags + labwc + Waybar + Steam/Proton static package checks: PASS"
echo "Physical Fortnite, Warframe, Wi-Fi, audio, suspend and RAM tests remain pending."
 || {
  echo "The initramfs does not contain the live-boot discovery script (scripts/live)." >&2
  exit 15
}
printf '%s\n' "$INITRD_LIST" | grep -Eq '(^|/)udev
[[ -s "$TMP/filesystem.squashfs" ]] || { echo "Missing live/filesystem.squashfs." >&2; exit 15; }
unsquashfs -s "$TMP/filesystem.squashfs" >/dev/null
unsquashfs -ll "$TMP/filesystem.squashfs" > "$TMP/tree.txt"
xorriso -osirrox on -indev "$ISO" -extract /boot/grub/grub.cfg "$TMP/grub.cfg" >/dev/null 2>&1

required=(
  "usr/bin/labwc" "usr/bin/waybar" "usr/bin/wofi" "usr/bin/foot" "usr/bin/pcmanfm"
  "usr/bin/firefox-esr" "usr/bin/novaos-hardware-center" "usr/libexec/novaos-driver-manager"
  "usr/libexec/novaos-hwctl" "usr/libexec/novaos-asus-bios" "usr/bin/novaos-epic-setup"
  "etc/systemd/system/novaos-driver-update.service" "etc/systemd/system/novaos-driver-update.timer"
  "usr/lib/systemd/system/novaos-power-limit.service" "usr/local/sbin/novaos-eac-check"
  "usr/lib/firmware/mediatek/WIFI_MT7902_patch_mcu_1_1_hdr.bin"
  "usr/lib/firmware/mediatek/WIFI_RAM_CODE_MT7902_1.bin"
  "usr/lib/firmware/mediatek/BT_RAM_CODE_MT7902_1_1_hdr.bin"
  "live/vmlinuz" "live/initrd.img"
  "etc/greetd/config.toml" "etc/novaos/waybar.jsonc" "etc/novaos/waybar.css"
  "etc/default/grub.d/60-novaos-eac.cfg" "etc/sysctl.d/99-novaos-eac.conf"
  "etc/os-release" "etc/novaos-release"
)
for path in "${required[@]}"; do
  grep -Fq "$path" "$TMP/tree.txt" || { echo "Missing from live filesystem: $path" >&2; exit 16; }
done

# Never pipe unsquashfs into grep -q: grep exits early and pipefail reports a
# false failure when unsquashfs receives SIGPIPE. Extract metadata first.
for metadata in etc/os-release etc/novaos-release etc/passwd; do
  unsquashfs -cat "$TMP/filesystem.squashfs" "$metadata" > "$TMP/${metadata//\//_}"
done
grep -Fq 'PRETTY_NAME="NOVAOS 2.0.0' "$TMP/etc_os-release"
grep -Fq 'NOVAOS_VERSION=2.0.0' "$TMP/etc_novaos-release"
grep -Eq '^greeter:[^:]*:[0-9]+:[0-9]+:.*:/var/lib/greetd:/usr/sbin/nologin' "$TMP/etc_passwd"
grep -Eq '^nova:[^:]*:1000:1000:' "$TMP/etc_passwd"

grep -Fq 'intel_iommu=on' "$TMP/grub.cfg"
grep -Fq 'iommu.passthrough=0' "$TMP/grub.cfg"
grep -Fq 'lockdown=integrity' "$TMP/grub.cfg"
grep -Fq 'sysctl.kernel.kexec_load_disabled=1' "$TMP/grub.cfg"
grep -Fq 'lsm=landlock,lockdown,yama,integrity,apparmor,bpf' "$TMP/grub.cfg"
grep -Fq 'insmod tpm' "$TMP/grub.cfg"

unsquashfs -cat "$TMP/filesystem.squashfs" var/lib/dpkg/status > "$TMP/dpkg-status"
# Verify the packaged kernel was built with all EAC Linux v2 prerequisites.
KERNEL_CONFIG="$(grep -E 'boot/config-[0-9]' "$TMP/tree.txt" | sort -V | tail -1 | sed 's#^.*/boot/##')"
[[ -n "$KERNEL_CONFIG" ]] || { echo "Missing packaged kernel config." >&2; exit 17; }
unsquashfs -cat "$TMP/filesystem.squashfs" "boot/$KERNEL_CONFIG" > "$TMP/kernel-config"
for required_config in CONFIG_SECURITY=y CONFIG_SECURITY_LOCKDOWN_LSM=y CONFIG_BPF=y CONFIG_BPF_SYSCALL=y CONFIG_BPF_LSM=y CONFIG_IOMMU_SUPPORT=y CONFIG_INTEL_IOMMU=y; do
  grep -Fxq "$required_config" "$TMP/kernel-config" || {
    echo "Kernel is missing EAC capability: $required_config" >&2
    exit 17
  }
done
has_package() {
  local package="$1" architecture="$2"
  awk -v p="$package" -v a="$architecture" '
    BEGIN { RS=""; FS="\n" }
    {
      match_p=0; match_a=0
      for (i=1; i<=NF; i++) {
        if ($i == "Package: " p) match_p=1
        if ($i == "Architecture: " a) match_a=1
      }
      if (match_p && match_a) found=1
    }
    END { exit !found }
  ' "$TMP/dpkg-status"
}
for package in linux-image-amd64 shim-signed grub-efi-amd64-signed greetd tuigreet labwc waybar steam-installer calamares apparmor sbsigntool procps pipewire-alsa wireplumber gir1.2-gtk-4.0; do
  has_package "$package" amd64 || { echo "Missing installed package: $package:amd64" >&2; exit 17; }
done
# Debian packages steam-devices is Architecture: all, not amd64.
has_package steam-devices all || { echo "Missing installed package: steam-devices:all" >&2; exit 17; }
for package in firmware-mediatek firmware-sof-signed firmware-intel-sound alsa-ucm-conf alsa-topology-conf; do
  has_package "$package" all || { echo "Missing firmware/audio package: $package:all" >&2; exit 17; }
done
awk 'BEGIN { RS=""; FS="\\n" } {
  package=0; installed=0; version=0
  for (i=1; i<=NF; i++) {
    if ($i == "Package: linux-image-amd64") package=1
    if ($i == "Status: install ok installed") installed=1
    if ($i ~ /^Version: 7\./) version=1
  }
  if (package && installed && version) found=1
} END { exit !found }' "$TMP/dpkg-status" || {
  echo "Installed Debian kernel is not the signed 7.x backports line required by the MT7902 profile." >&2
  exit 17
}
for package in libvulkan1 libgl1-mesa-dri mesa-vulkan-drivers; do
  has_package "$package" i386 || { echo "Missing 32-bit gaming library: $package:i386" >&2; exit 18; }
done

for legacy in usr/bin/openbox usr/bin/plank usr/bin/picom usr/bin/gnome-shell usr/bin/kwin_x11 usr/bin/xfce4-session usr/bin/lord-server; do
  if grep -Fq "$legacy" "$TMP/tree.txt"; then
    echo "Legacy or heavier desktop component found: $legacy" >&2
    exit 19
  fi
done

sha256sum "$ISO"
echo "NOVAOS MINIMAL ISO QA: PASS"
echo "BIOS + UEFI + Debian shim/GRUB/kernel signatures + GPT ESP: PASS"
echo "EAC Linux v2 flags + labwc + Waybar + Steam/Proton static package checks: PASS"
echo "Physical Fortnite, Warframe, Wi-Fi, audio, suspend and RAM tests remain pending."
 || {
  echo "The initramfs does not contain udev, required for live media discovery." >&2
  exit 15
}
xorriso -osirrox on -indev "$ISO" -extract /live/filesystem.squashfs "$TMP/filesystem.squashfs" >/dev/null 2>&1
[[ -s "$TMP/filesystem.squashfs" ]] || { echo "Missing live/filesystem.squashfs." >&2; exit 15; }
unsquashfs -s "$TMP/filesystem.squashfs" >/dev/null
unsquashfs -ll "$TMP/filesystem.squashfs" > "$TMP/tree.txt"
xorriso -osirrox on -indev "$ISO" -extract /boot/grub/grub.cfg "$TMP/grub.cfg" >/dev/null 2>&1

required=(
  "usr/bin/labwc" "usr/bin/waybar" "usr/bin/wofi" "usr/bin/foot" "usr/bin/pcmanfm"
  "usr/bin/firefox-esr" "usr/bin/novaos-hardware-center" "usr/libexec/novaos-driver-manager"
  "usr/libexec/novaos-hwctl" "usr/libexec/novaos-asus-bios" "usr/bin/novaos-epic-setup"
  "etc/systemd/system/novaos-driver-update.service" "etc/systemd/system/novaos-driver-update.timer"
  "usr/lib/systemd/system/novaos-power-limit.service" "usr/local/sbin/novaos-eac-check"
  "usr/lib/firmware/mediatek/WIFI_MT7902_patch_mcu_1_1_hdr.bin"
  "usr/lib/firmware/mediatek/WIFI_RAM_CODE_MT7902_1.bin"
  "usr/lib/firmware/mediatek/BT_RAM_CODE_MT7902_1_1_hdr.bin"
  "live/vmlinuz" "live/initrd.img"
  "etc/greetd/config.toml" "etc/novaos/waybar.jsonc" "etc/novaos/waybar.css"
  "etc/default/grub.d/60-novaos-eac.cfg" "etc/sysctl.d/99-novaos-eac.conf"
  "etc/os-release" "etc/novaos-release"
)
for path in "${required[@]}"; do
  grep -Fq "$path" "$TMP/tree.txt" || { echo "Missing from live filesystem: $path" >&2; exit 16; }
done

# Never pipe unsquashfs into grep -q: grep exits early and pipefail reports a
# false failure when unsquashfs receives SIGPIPE. Extract metadata first.
for metadata in etc/os-release etc/novaos-release etc/passwd; do
  unsquashfs -cat "$TMP/filesystem.squashfs" "$metadata" > "$TMP/${metadata//\//_}"
done
grep -Fq 'PRETTY_NAME="NOVAOS 2.0.0' "$TMP/etc_os-release"
grep -Fq 'NOVAOS_VERSION=2.0.0' "$TMP/etc_novaos-release"
grep -Eq '^greeter:[^:]*:[0-9]+:[0-9]+:.*:/var/lib/greetd:/usr/sbin/nologin' "$TMP/etc_passwd"
grep -Eq '^nova:[^:]*:1000:1000:' "$TMP/etc_passwd"

grep -Fq 'intel_iommu=on' "$TMP/grub.cfg"
grep -Fq 'iommu.passthrough=0' "$TMP/grub.cfg"
grep -Fq 'lockdown=integrity' "$TMP/grub.cfg"
grep -Fq 'sysctl.kernel.kexec_load_disabled=1' "$TMP/grub.cfg"
grep -Fq 'lsm=landlock,lockdown,yama,integrity,apparmor,bpf' "$TMP/grub.cfg"
grep -Fq 'insmod tpm' "$TMP/grub.cfg"

unsquashfs -cat "$TMP/filesystem.squashfs" var/lib/dpkg/status > "$TMP/dpkg-status"
# Verify the packaged kernel was built with all EAC Linux v2 prerequisites.
KERNEL_CONFIG="$(grep -E 'boot/config-[0-9]' "$TMP/tree.txt" | sort -V | tail -1 | sed 's#^.*/boot/##')"
[[ -n "$KERNEL_CONFIG" ]] || { echo "Missing packaged kernel config." >&2; exit 17; }
unsquashfs -cat "$TMP/filesystem.squashfs" "boot/$KERNEL_CONFIG" > "$TMP/kernel-config"
for required_config in CONFIG_SECURITY=y CONFIG_SECURITY_LOCKDOWN_LSM=y CONFIG_BPF=y CONFIG_BPF_SYSCALL=y CONFIG_BPF_LSM=y CONFIG_IOMMU_SUPPORT=y CONFIG_INTEL_IOMMU=y; do
  grep -Fxq "$required_config" "$TMP/kernel-config" || {
    echo "Kernel is missing EAC capability: $required_config" >&2
    exit 17
  }
done
has_package() {
  local package="$1" architecture="$2"
  awk -v p="$package" -v a="$architecture" '
    BEGIN { RS=""; FS="\n" }
    {
      match_p=0; match_a=0
      for (i=1; i<=NF; i++) {
        if ($i == "Package: " p) match_p=1
        if ($i == "Architecture: " a) match_a=1
      }
      if (match_p && match_a) found=1
    }
    END { exit !found }
  ' "$TMP/dpkg-status"
}
for package in linux-image-amd64 shim-signed grub-efi-amd64-signed greetd tuigreet labwc waybar steam-installer calamares apparmor sbsigntool procps pipewire-alsa wireplumber gir1.2-gtk-4.0; do
  has_package "$package" amd64 || { echo "Missing installed package: $package:amd64" >&2; exit 17; }
done
# Debian packages steam-devices is Architecture: all, not amd64.
has_package steam-devices all || { echo "Missing installed package: steam-devices:all" >&2; exit 17; }
for package in firmware-mediatek firmware-sof-signed firmware-intel-sound alsa-ucm-conf alsa-topology-conf; do
  has_package "$package" all || { echo "Missing firmware/audio package: $package:all" >&2; exit 17; }
done
awk 'BEGIN { RS=""; FS="\\n" } {
  package=0; installed=0; version=0
  for (i=1; i<=NF; i++) {
    if ($i == "Package: linux-image-amd64") package=1
    if ($i == "Status: install ok installed") installed=1
    if ($i ~ /^Version: 7\./) version=1
  }
  if (package && installed && version) found=1
} END { exit !found }' "$TMP/dpkg-status" || {
  echo "Installed Debian kernel is not the signed 7.x backports line required by the MT7902 profile." >&2
  exit 17
}
for package in libvulkan1 libgl1-mesa-dri mesa-vulkan-drivers; do
  has_package "$package" i386 || { echo "Missing 32-bit gaming library: $package:i386" >&2; exit 18; }
done

for legacy in usr/bin/openbox usr/bin/plank usr/bin/picom usr/bin/gnome-shell usr/bin/kwin_x11 usr/bin/xfce4-session usr/bin/lord-server; do
  if grep -Fq "$legacy" "$TMP/tree.txt"; then
    echo "Legacy or heavier desktop component found: $legacy" >&2
    exit 19
  fi
done

sha256sum "$ISO"
echo "NOVAOS MINIMAL ISO QA: PASS"
echo "BIOS + UEFI + Debian shim/GRUB/kernel signatures + GPT ESP: PASS"
echo "EAC Linux v2 flags + labwc + Waybar + Steam/Proton static package checks: PASS"
echo "Physical Fortnite, Warframe, Wi-Fi, audio, suspend and RAM tests remain pending."
