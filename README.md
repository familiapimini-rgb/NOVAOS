# NOVAOS 2.0.0 — Minimal Secure Boot

**NOVAOS 2.0 es una edición Live e instalable basada en Debian 13 Trixie amd64.** Prioriza un escritorio Wayland pequeño, poco software residente, drivers y firmware Debian, y una cadena de arranque UEFI firmada.

No intenta imitar ni empaquetar LordOS, GNOME, KDE o macOS. El escritorio se compone de piezas ligeras y mantenidas por sus proyectos upstream.

## Escritorio NOVA

- **Compositor y gestor de ventanas:** labwc (Wayland).
- **Barra superior y Dock:** una sola instancia de Waybar con dos barras; la superior muestra menú NOVA, escritorios, reloj, red, sonido, batería y bandeja. El Dock inferior se oculta automáticamente y contiene accesos a Archivos, Firefox, Steam, Epic Games, Hardware Center e Instalador.
- **Lanzador:** Wofi.
- **Terminal:** Foot.
- **Archivos:** PCManFM.
- **Inicio de sesión:** greetd + tuigreet.
- **Audio:** PipeWire + WirePlumber.
- **Red:** NetworkManager.
- **Bloqueo e inactividad:** swaylock + swayidle.

No se instala Docker Engine, un daemon de contenedores, un servidor X11 completo, Plank, Picom, GNOME Shell ni KDE Plasma. XWayland solo se utiliza como compatibilidad para aplicaciones que aún lo necesitan.

La meta es reducir procesos y consumo en reposo, pero **no se publicará una cifra de RAM como medida real hasta medirla después de arrancar la ISO en hardware físico**.

## Gaming y requisitos de seguridad

NOVAOS prepara el sistema para los requisitos de plataforma de Fortnite en Linux (beta) y para Steam/Proton:

- Kernel Debian firmado, shim firmado por Microsoft y GRUB EFI firmado por Debian.
- Secure Boot UEFI.
- TPM 2.0 / Intel PTT y arranque medido.
- Intel VT-d / IOMMU activado con passthrough deshabilitado.
- Kernel lockdown en modo integrity.
- BPF LSM y AppArmor.
- kexec deshabilitado.
- Mesa/Vulkan y bibliotecas i386 para juegos y runtimes de 32 bits.
- Kernel firmado de Debian Trixie Backports y firmware MediaTek actual para dar soporte al Wi-Fi MT7902 del ASUS X1502VA.

**Fortnite:** requiere instalar el Epic Games Launcher oficial para Linux y completar la configuración EAC de Debian. La beta Linux no habilita todavía los torneos. Una ISO preparada no equivale a certificación de Epic ni garantiza que cada equipo supere la comprobación de EAC.

**Warframe:** se instala desde Steam y se ejecuta con Proton. No hay cliente Linux nativo oficial. La compatibilidad puede variar con las actualizaciones del juego y de Proton.

El diagnóstico local está disponible con:

    sudo /usr/local/sbin/novaos-eac-check

En el firmware del portátil deben estar activos Secure Boot, Intel PTT/TPM 2.0 e Intel VT-d. La entrada "Safe graphics" del menú de arranque es para recuperación gráfica: no aplica el perfil de seguridad de gaming.

## Centro de hardware NOVA

NOVA Hardware Center inspecciona IDs PCI/USB, módulos del kernel, firmware solicitado y fallos de firmware. Las recomendaciones de paquetes provienen de repositorios Debian firmados y de firmware distribuido para el kernel que corresponda. Las actualizaciones UEFI se ofrecen únicamente mediante LVFS/fwupd cuando el fabricante publica una cápsula compatible con el dispositivo. No se instalan drivers aleatorios, ejecutables Windows ni módulos DKMS sin firma reconocida.

## Construcción reproducible

La edición mínima no utiliza el submódulo LordOS. El constructor crea una raíz Debian Trixie con debootstrap, instala los paquetes necesarios, prepara la ESP firmada, genera la ISO híbrida y crea el SHA-256.

En Debian/Ubuntu amd64 con permisos root y al menos 6 GiB de espacio libre:

    git clone https://github.com/familiapimini-rgb/NOVAOS.git
    cd NOVAOS
    git checkout novaos-secureboot-eac
    sudo ./scripts/build-novaos-minimal.sh
    ./scripts/test-novaos-minimal-iso.sh output/NOVAOS-2.0.0-amd64.iso

La salida esperada es:

- `output/NOVAOS-2.0.0-amd64.iso`
- `output/NOVAOS-2.0.0-amd64.iso.sha256`

La compilación de GitHub Actions usa el workflow `.github/workflows/build-novaos-minimal.yml`. Una preview solo se publica después de completar la construcción y la QA estática; cuando la ISO supera 2 GB, se publica dividida en partes con verificación SHA-256.

## Estado de validación

Las comprobaciones automatizadas cubren scripts, estructura SquashFS, ISO9660, catálogo BIOS/UEFI, GPT sin solapamientos, tipo de partición ESP, coincidencia de la ESP añadida con la imagen EFI de El Torito, firmas PE/COFF, kernel, paquetes, firmware y parámetros de arranque.

Las pruebas físicas de arranque con Secure Boot/TPM/IOMMU, Wi-Fi/BT, audio, suspensión, consumo de RAM, Fortnite/EAC y Warframe/Proton deben realizarse en los equipos de destino. No se declara ninguna de esas pruebas como aprobada antes de hacerlas.

## Licencias

NOVAOS integra paquetes Debian y software libre de terceros. Se conservan los avisos de copyright y licencias de cada componente; consulta los directorios de documentación y los avisos que acompañan a los paquetes instalados. Las marcas de terceros no se presentan como marcas de NOVAOS.
