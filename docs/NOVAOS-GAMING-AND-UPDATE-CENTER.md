# NOVAOS gaming and hardware update center

## Hardware inventory and updates
The updater inventories PCI and USB IDs, active modules, module versions and Debian package versions. It compares installed packages with signed APT candidates, then updates supported firmware, microcode, Mesa and the Debian-signed kernel. The ASUS X1502VA profile selects MediaTek, Intel graphics, Intel SOF/audio and Intel microcode even if a module is not yet bound.

Updates run weekly as a low-priority systemd oneshot task; no update daemon remains resident between checks.

## Components without automatic support
The Hardware Center includes a comparison against official Debian package candidates and a manual guide that prints device IDs and safe installation steps. If no Linux kernel module or firmware exists, NOVA reports the component as unsupported. Windows .exe/.inf installers are not Linux drivers. Third-party DKMS modules can conflict with Secure Boot/EAC trust.

## Games
Steam + Proton and 64/32-bit Mesa/Vulkan are included. Warframe is installed through Steam by the user. Epic Games Launcher is installed only when the EPIC Dock icon is clicked, keeping the base ISO and idle footprint smaller. The helper downloads the official Epic x86-64 Debian package over HTTPS, verifies package identity/architecture, and installs it with APT. Install Fortnite inside Epic and follow Epic's EAC Linux v2 Debian steps.

Epic official Linux support:
https://launcher.epicgames.com/
https://www.epicgames.com/help/c-34254770/c-38015632/can-i-play-fortnite-on-linux-a22610900
