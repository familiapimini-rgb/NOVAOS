# NOVAOS BASIC — guía de instalación y gaming

## Estado de compatibilidad

NOVAOS BASIC se construye sobre Debian 13 amd64. Fortnite Linux beta utiliza el Epic Games Launcher nativo para Linux y Proton; EAC Linux v2 comprueba el arranque seguro, TPM 2.0, IOMMU y las protecciones del kernel. Debian está incluido en la guía de configuración EAC y el launcher oficial admite Debian 12 o posterior. NOVAOS no está certificado por Epic: hay que validar el arranque y EAC en el equipo real.

Warframe se instala con Steam y Proton. Su funcionamiento puede variar con actualizaciones del juego/Proton y no se declara probado en el VivoBook hasta hacer una sesión real.

## 1. Preparar UEFI del ASUS VivoBook X1502VA

1. Antes de cambiar firmware, conserva una copia de la clave de recuperación de BitLocker/Device Encryption de Windows, si está activo.
2. Conecta el cargador y reinicia pulsando F2 para entrar al UEFI.
3. Usa modo UEFI; desactiva CSM/Legacy si aparece.
4. Activa Intel PTT / TPM 2.0, Intel VT-d (IOMMU) y Secure Boot.
5. En Secure Boot conserva las claves estándar/factory keys y el modo Standard. No borres las claves, no inscribas claves personales y no uses Setup Mode para el arranque gaming.
6. Guarda cambios. Si una opción no aparece, no fuerces una modificación oculta: documenta la versión de BIOS y consulta ASUS.

EAC necesita claves Secure Boot reconocidas por Epic; una clave auto-firmada por el usuario no es sustituto válido. Los torneos Fortnite siguen sin estar soportados en Linux beta.

## 2. Crear USB y probar NOVAOS

1. Descarga la ISO publicada en Releases y su archivo SHA256.
2. Verifica el hash antes de escribir el USB.
3. Escribe la ISO con Rufus en modo DD o balenaEtcher. El USB se borrará.
4. Arranca con Esc y elige la entrada UEFI del USB.
5. Selecciona NOVAOS Live. Antes de instalar, verifica Wi-Fi, Bluetooth, audio, brillo, suspensión y teclado/touchpad.
6. Ejecuta el diagnóstico:
   ```bash
   sudo novaos-eac-check
   mokutil --sb-state
   sudo tpm2_getcap properties-fixed
   ```
7. No instales en el disco interno hasta comprobar que Live funciona y que tienes copia de seguridad. El instalador puede borrar particiones si se elige esa opción.

## 3. NOVA Updater: drivers, firmware y kernel

Abre NOVA Hardware Center → Hardware y drivers.

1. Pulsa “Escanear todos los dispositivos” y luego “Identificar drivers por IDs PCI/USB”.
2. Pulsa “Buscar y actualizar drivers compatibles”.
3. El actualizador consulta IDs PCI/USB y módulos del kernel, y selecciona paquetes de firmware compatibles desde repositorios APT Debian firmados.
4. Actualiza kernel firmado, firmware, microcódigo Intel y Mesa/Vulkan desde Debian y Debian Backports.
5. Reinicia para cargar kernel y firmware nuevos; vuelve a ejecutar el diagnóstico.

También se puede usar desde terminal:
```bash
sudo apt update
sudo /usr/libexec/novaos-driver-manager scan
sudo /usr/libexec/novaos-driver-manager drivers-update
sudo reboot
```

NOVA no instala drivers Windows .exe, paquetes .run aleatorios, módulos DKMS sin firma reconocida ni drivers de una placa “parecida”. En Linux el driver suele venir en el kernel; el firmware se distribuye como paquete.

## 4. BIOS/UEFI y firmware de dispositivos

Primero abre NOVA Hardware Center → BIOS / UEFI.

1. Pulsa “Buscar BIOS/UEFI y firmware compatible”. NOVA usa fwupd/LVFS y muestra solo cápsulas publicadas para el identificador exacto del equipo.
2. Si aparece una actualización compatible, conecta el cargador, lee las notas, guarda trabajo y usa “Instalar actualizaciones ofrecidas por fwupd”. No apagues ni suspendas durante el proceso.
3. Si no aparece ninguna actualización, significa que LVFS no ofrece una cápsula compatible; no significa que exista una BIOS universal que NOVA pueda instalar.
4. Para BIOS ASUS usa exclusivamente el soporte oficial del modelo exacto X1502VA: https://www.asus.com/co/laptops/for-home/vivobook/vivobook-15-x1502/helpdesk_bios?model2Name=X1502VA
5. La página ASUS consultada ofrece BIOS 306 para EZ Flash. Comprueba primero la versión instalada. Si el equipo ya muestra X1502VA.306, no actualices ni hagas downgrade salvo que ASUS publique una revisión posterior o una instrucción específica.
6. Si necesitas actualizar por EZ Flash: descarga “BIOS for ASUS EZ Flash Utility” para X1502VA, extrae el archivo BIOS, cópialo a una memoria USB FAT32, reinicia a UEFI con F2, abre Advanced Mode y ASUS EZ Flash, selecciona el archivo correspondiente y confirma solo si el modelo coincide exactamente. Mantén el cargador conectado y no interrumpas el proceso. Sigue la guía ASUS enlazada en la misma página.

Nunca flashees BIOS desde un archivo de Windows con Wine, nunca uses BIOS de X1502 diferente, nunca desconectes el cargador y nunca interrumpas el flasheo. Una actualización de BIOS puede restablecer opciones UEFI; después vuelve a verificar PTT, VT-d e Secure Boot.

## 5. Instalar Fortnite

1. Descarga el nuevo Epic Games Launcher nativo para Linux desde https://launcher.epicgames.com/ (Linux o el paquete .deb oficial).
2. En Debian/NOVAOS instala el .deb oficial con el instalador gráfico o:
   ```bash
   sudo apt install ./EpicGamesLauncher-x86_64.deb
   ```
3. Abre Epic Games Launcher, inicia sesión e instala Fortnite.
4. Sigue los pasos EAC Linux v2 para Debian indicados por Epic/Easy Anti-Cheat: https://www.easy.ac/support/articles
5. Reinicia cuando la guía lo indique y ejecuta `sudo novaos-eac-check`.
6. Inicia Fortnite desde Epic Games Launcher. EAC realiza su propia validación al arrancar; que el diagnóstico local pase no equivale a una certificación de Epic.

Epic confirma la beta Linux desde el 2 de diciembre de 2026, mediante Proton y el nuevo Epic Games Launcher. Los torneos no están disponibles actualmente en Linux.

## 6. Instalar Warframe

1. Abre Steam y entra a tu cuenta.
2. Instala Warframe desde la biblioteca/tienda.
3. En Steam → Settings → Compatibility, activa Steam Play para títulos compatibles y selecciona Proton Experimental para Warframe si el juego no elige una versión adecuada.
4. Instala, inicia el juego y deja que complete shaders y actualizaciones.
5. Si una actualización rompe el inicio, prueba otra versión estable de Proton desde las propiedades de Warframe → Compatibility.

## 7. Diagnóstico y recuperación

- Si Wi-Fi no aparece: usa cable/USB tethering, ejecuta el escaneo de Hardware Center y guarda la salida PCI/USB. No descargues un driver aleatorio.
- Si EAC falla: revisa Secure Boot, TPM/PTT, VT-d/IOMMU, kernel firmado y las opciones que reporte `novaos-eac-check`. No desactives Secure Boot para “arreglarlo”.
- Si el Live USB no arranca: prueba otro puerto USB y comprueba que seleccionaste la entrada UEFI. No instales hasta que el modo Live arranque.
- Si un firmware falla: no repitas el flasheo a ciegas; consulta ASUS o el fabricante del dispositivo.

## Fuentes oficiales

- Fortnite Linux beta y requisitos: https://www.epicgames.com/help/c-34254770/c-38015632/linux-a22610900
- Epic Games Launcher Preview: https://launcher.epicgames.com/
- ASUS X1502VA BIOS/firmware: https://www.asus.com/co/laptops/for-home/vivobook/vivobook-15-x1502/helpdesk_bios?model2Name=X1502VA
- LVFS: https://fwupd.org/
