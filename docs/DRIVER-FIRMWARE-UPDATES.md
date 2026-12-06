# NOVAOS: drivers, firmware and BIOS/UEFI update policy

NOVAOS identifies hardware by PCI/PCIe and USB vendor/product IDs and Linux modalias values, not by motherboard marketing name alone. The diagnostic reports the active kernel module, candidate modules, module package ownership and firmware blobs requested by each module.

## Trusted update channels

1. Debian stable APT archives: signed kernel modules, firmware packages, microcode and Mesa.
2. Debian trixie-backports: Debian-signed kernel and graphics packages for supported hardware.
3. LVFS through fwupd: BIOS/UEFI capsules, dock, SSD, peripheral and other device firmware when the vendor publishes matching signed metadata.

fwupd/LVFS uses device GUIDs and optional hardware CHIDs to match a firmware release to an exact device variant. If a laptop BIOS is not offered by fwupd, NOVAOS reports that fact and points to the OEM portal; it does not guess a BIOS image or flash a Windows .exe.

NOVAOS never scrapes random driver sites, executes .run/.exe installers, installs unsigned kernel modules, or silently adds third-party repositories. A vendor-supplied Linux package may be supported in a later adapter only after its repository key, package signature, hardware IDs and Secure Boot module-signing path are validated.

A missing motherboard-specific control panel does not necessarily mean Linux lacks chipset support. Most laptop components are driven individually by the kernel (ACPI, PCI, USB, I2C, graphics, Wi-Fi, audio, NVMe). Embedded-controller functions and vendor-only utilities may have no public Linux interface.

## User workflow

- Hardware Center → Hardware y drivers → scan IDs to see the actual chip IDs and module mapping.
- Hardware Center → update drivers to refresh Debian package metadata and update the supported kernel/firmware/graphics stack.
- Hardware Center → BIOS/UEFI → check LVFS offers; install is a separate, explicit action.
- Reboot after a kernel/module update. Firmware update may schedule an offline UEFI reboot; keep AC power connected.
