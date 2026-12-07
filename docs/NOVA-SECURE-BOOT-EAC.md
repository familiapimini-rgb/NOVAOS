# NOVAOS Secure Boot y gaming con EAC Linux v2

## Objetivo

NOVAOS amd64 incorpora la cadena de arranque firmada de Debian 13 y los parámetros de seguridad de plataforma que Epic exige para Easy Anti-Cheat Linux v2. La base Debian se conserva; NOVAOS mantiene su identidad, escritorio, configuración y herramientas propias. El código upstream de LordOS se utiliza como motor técnico integrado y adaptado, no como marca ni como diseño final del producto.

## Integración realizada en la build

- Kernel Debian amd64 firmado por Debian.
- UEFI: shim firmado por Microsoft UEFI CA, GRUB firmado por Debian UEFI CA y MokManager firmado por Debian.
- La partición EFI de la ISO usa `EFI/BOOT/BOOTX64.EFI` (shim), `grubx64.efi` y `mmx64.efi`.
- El instalador invoca `grub-install --uefi-secure-boot` y registra `shimx64.efi` como cargador de firmware.
- GRUB mide comandos y ficheros a través del módulo TPM cuando el módulo está disponible.
- Parámetros de kernel: `intel_iommu=on iommu.passthrough=0 iommu.strict=1 lockdown=integrity lsm=landlock,lockdown,yama,integrity,apparmor,bpf apparmor=1 security=apparmor`.
- `kernel.kexec_load_disabled=1` y `kernel.kexec_file_load_disabled=1` se aplican mediante sysctl.
- AppArmor y herramientas TPM/MOK se incluyen en el sistema.
- Steam Installer y Steam Devices quedan preinstalados; Debian multiarch i386 y bibliotecas Mesa/Vulkan de 32 bits se preparan para Steam/Proton y juegos como Warframe.
- `novaos-eac-check` informa de Secure Boot, Lockdown, BPF LSM, AppArmor, kexec, IOMMU y el registro TPM.

## Requisitos del equipo

Para el Intel Core i5-13420H, Intel documenta compatibilidad con VT-d. El firmware de cada portátil también debe exponer y habilitar la función. Para Fortnite se necesita:

1. UEFI activado y CSM/Legacy desactivado.
2. Secure Boot activado con las claves estándar de fábrica; no borrar ni sustituir las claves Debian/Microsoft.
3. TPM 2.0 / Intel PTT activado.
4. Intel VT-d activado.
5. Arrancar el perfil NOVAOS firmado y ejecutar `sudo novaos-eac-check`.

Si el portátil no ofrece PTT/TPM 2.0, Secure Boot o VT-d en su firmware, no se puede garantizar EAC aunque el procesador soporte VT-d.

## Límites importantes

- La documentación de Epic reconoce Debian Secure Boot CA y Microsoft UEFI CA como claves admitidas; eso hace viable una distribución Debian derivada, pero no significa que Epic haya certificado específicamente NOVAOS.
- Fortnite está en beta para Linux desde el 2 de diciembre de 2026. Los torneos no están habilitados en Linux por ahora.
- La ISO se debe validar con firmas y pruebas UEFI reales antes de declararla lista. La QA estática no reemplaza un arranque físico con Secure Boot activado ni una sesión real de Fortnite/EAC.
- El servicio EAC Linux se instala cuando el launcher/juego oficial lo solicita; NOVAOS no incluye ni falsifica el servicio de Epic.
- Warframe se instala desde Steam y se ejecuta mediante Proton; Steam Installer y las bibliotecas de 32 bits quedan incluidas, pero su compatibilidad y rendimiento deben probarse en la GPU y la sesión Wayland reales.

## Comprobación tras instalar

Ejecutar:

```bash
sudo novaos-eac-check
mokutil --sb-state
cat /sys/kernel/security/lockdown
cat /sys/kernel/security/lsm
sysctl kernel.kexec_load_disabled
```

Si cualquier comprobación falla, Fortnite puede rechazar el inicio. No desactivar Secure Boot ni añadir claves MOK propias para intentar sortear EAC: Epic requiere claves conocidas y verificables.

## Referencias oficiales

- Epic, requisitos EAC Linux v2: https://onlineservices.epicgames.com/news/introducing-easy-anti-cheat-linux-v2
- Epic, Fortnite en Linux beta: https://onlineservices.epicgames.com/news/eac-linux-v2-brings-fortnite-to-linux-in-beta
- Debian Secure Boot: https://wiki.debian.org/SecureBoot
- Intel i5-13420H: https://www.intel.com/content/www/us/en/products/sku/232173/intel-core-i513420h-processor-12m-cache-up-to-4-60-ghz/specifications.html
