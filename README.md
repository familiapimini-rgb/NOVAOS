# NOVAOS 1.0.0

**Sistema operativo Linux instalable y Live. No es una aplicación web.**

NOVAOS es un escritorio original inspirado visual y funcionalmente en macOS y Cutefish. Está diseñado para equipos antiguos que aún soporten x86_64, computadores modestos y hardware moderno.

## Requisito visual obligatorio

**TODAS las ediciones y perfiles tienen el mismo diseño glass:** barra superior fina y translúcida, dock inferior flotante con transparencia real, desenfoque, zoom y auto-ocultación; menú translúcido junto al botón NOVA; ventanas con controles de color a la izquierda y superficies suaves. Nunca se elimina el dock, la barra ni el efecto glass por tener poca RAM. Solo se ajusta la intensidad del blur para conservar fluidez.

NOVA implementa su propia identidad con software abierto. Reproduce patrones de interacción de escritorios modernos sin instalar macOS ni empaquetar Cutefish como producto terminado.

## Objetivos de ingeniería

- ISO híbrida Live e instalable para BIOS heredado y UEFI x86_64 (amd64).
- Debian Installer disponible al arrancar y desde el menú principal glass del escritorio Live.
- Escritorio X11 ligero: Openbox, Plank, Tint2, jgmenu y Picom.
- Picom usa OpenGL/GLX y blur dual-kawase para desenfoque real de los fondos detrás del dock y los menús; si el controlador gráfico no ofrece OpenGL compatible, NOVA cambia automáticamente a XRender como modo de compatibilidad.
- Meta de RAM para escritorio en reposo: **menos de 1 GiB**, con objetivo de diseño de 500–700 MiB. Esta cifra debe medirse en equipos reales; todavía no es un resultado certificado.
- Dock, barra y menú glass presentes en todos los perfiles.
- ISO objetivo <= 3.5 GB para memorias USB de 4 GB.
- Español Colombia y America/Bogota como valores iniciales.
- GPS/ubicación cuando hay receptor compatible y gpsd configurado.

## Experiencia NOVA

- **NOVA Bar:** barra superior glass a todo lo ancho, altura reducida, menú NOVA a la izquierda, bandeja de red/Bluetooth, controles de estado y reloj.
- **NOVA Dock:** dock inferior horizontal, ancho y bajo, centrado y flotante; superficie glass translúcida con blur de fondo, borde fino, zoom suave y auto-ocultación real. Tamaños compacto/estándar/ancho.
- **NOVA Nature:** fondos originales de lago alpino, bosque con neblina y costa oceánica; Golden Gate queda como alternativa en NOVA Personalize.
- **NOVA Menu:** menú translúcido desplegado junto al puntero/botón, no en el centro de la pantalla.
- **NOVA Control Center:** accesos a Wi-Fi, Bluetooth, volumen, brillo, pantallas, apariencia, ubicación y actualizaciones.
- **NOVA Volume / Brightness:** controles gráficos deslizantes, además de las teclas multimedia y de brillo.
- **NOVA Device Center:** HardInfo2 para consultar procesador, memoria, gráficos, placa, almacenamiento, USB, red y periféricos detectados.
- **NOVA Drivers:** diagnóstico de dispositivos PCI/USB, módulos del kernel, errores de firmware y recomendación NVIDIA cuando aplique; no instala controladores propietarios sin autorización.
- **NOVA Lock:** bloqueo protegido por LightDM/Slick Greeter, con fondo NOVA, usuario/avatar, contraseña, reloj y opciones de energía.
- **NOVA Finder:** gestor de archivos ligero basado en PCManFM.
- **NOVA Personalize:** perfil Auto/Eco/Equilibrado/Visual, tamaño y ocultación del dock, fondos Golden Gate y apariencia clara/oscura.
- **NOVA Boot:** Plymouth con logo NOVA centrado y barra de progreso horizontal bajo el logo; al entrar al escritorio suena un tono original de inicio.
- **NOVA Browser:** NetSurf predeterminado para reducir memoria y espacio. Algunas webs modernas pueden no funcionar plenamente; Firefox ESR puede instalarse en equipos con RAM suficiente.
- **NOVA Location:** lectura de GPS con receptor compatible y gpsd configurado.

## Integración de hardware

NetworkManager y su applet gestionan Wi-Fi y Ethernet. La ISO declara explícitamente `wpasupplicant` y `wireless-regdb` —no depende de las recomendaciones opcionales de APT— además de `iw`, firmware Intel/Realtek/Broadcom/Atheros/MediaTek/Qualcomm y el resto del firmware Debian habilitado en `non-free-firmware`. El servicio `nova-hardware-enable` desbloquea bloqueos de radio por software (`rfkill`), activa Wi-Fi y Bluetooth e intenta cargar los módulos genéricos de entrada I2C/HID; no fuerza un controlador Wi-Fi que no corresponda al chipset. Para touchpads ELAN se instala Xorg `libinput` y se habilitan `i2c_hid_acpi`, `i2c_hid`, `hid_multitouch` y `elan_i2c`. Audio usa PipeWire/WirePlumber, `pipewire-alsa`, ALSA UCM, `rtkit` y el complemento Bluetooth de PipeWire. El diagnóstico NOVA Drivers muestra PCI/USB, radios, módulos, libinput, audio y errores de firmware.

**Límite de hardware:** NOVA puede quitar bloqueos de software, pero no puede anular un bloqueo físico (tecla Fn/interruptor), una radio deshabilitada desde BIOS/UEFI, ni sustituir el firmware/controlador específico que falte para un chipset desconocido. Por eso el soporte debe comprobarse en modelos reales; si el firmware no corresponde, NOVA Drivers debe identificar el dispositivo y el error.

NOVA Drivers muestra los módulos asociados a los dispositivos y errores de firmware del arranque. NVIDIA propietario se evalúa mediante nvidia-detect y se instala por separado solo cuando el modelo lo requiere. No existe un paquete que garantice todos los controladores para cualquier equipo: el soporte depende del chipset, firmware, kernel, BIOS/UEFI y pruebas físicas.



## Transparencia y compatibilidad del hardware

La siguiente capa visual emplea Picom GLX/OpenGL con desenfoque dual-kawase, esquinas redondeadas y sombras suaves para ventanas, paneles y menús compatibles. Cuando el controlador no ofrece GLX/OpenGL adecuado, se intenta XRender para mantener la transparencia y el escritorio utilizable. La intensidad del blur se adapta al perfil de memoria y puede cambiarse desde NOVA Personalize. El dock y la barra superior conservan sus superficies translúcidas; el blur depende de las capacidades reales del controlador gráfico.

La ISO instala explícitamente los paquetes que no deben quedar fuera por `--no-install-recommends`: `wpasupplicant`, `wireless-regdb`, `xserver-xorg-input-libinput`, `pipewire-alsa` y los módulos Bluetooth de PipeWire, entre otros. La herramienta NOVA Drivers reúne el diagnóstico necesario para distinguir entre radio bloqueada, firmware ausente, módulo no enlazado, touchpad I2C/ELAN y dispositivo de audio no detectado.

## Perfiles de hardware

| RAM | Perfil | Apariencia glass |
|---:|---|---|
| 1–1.9 GiB | Lite | Translucidez siempre activa, blur mínimo, dock con zoom |
| 2–3.9 GiB | Standard | Translucidez y blur moderado, dock con zoom |
| 4–7.9 GiB | Plus | Glass con blur y sombras moderadas |
| 8 GiB o más | Max | Glass con blur más amplio y animaciones más fluidas |

La cifra de RAM se medirá después de iniciar sesión, en reposo y sin navegador abierto. Una web moderna, vídeo o videollamada puede superar 1 GiB incluso en un sistema base ligero.

## Arquitectura inicial

Debian 13 Trixie amd64 + Xorg + Openbox + Plymouth. Plank dibuja el dock horizontal con zoom y auto-ocultación; Tint2 dibuja la barra superior; jgmenu presenta el menú glass junto al botón; Picom compone transparencia y blur. NetworkManager y Blueman gestionan conectividad; PipeWire/WirePlumber gestionan audio; YAD proporciona controles deslizantes; HardInfo2 muestra el inventario. LightDM con Slick Greeter proporciona la pantalla de inicio y el bloqueo mediante Light-Locker.

## Compatibilidad

La primera ISO es amd64; no arranca en CPUs exclusivamente de 32 bits. Los equipos antiguos que sí soportan x86_64 pueden probar esta edición. Una edición Legacy i386 requiere una base Debian distinta y se mantendrá separada. El soporte Wi-Fi, vídeo, audio, cámara, suspensión, brillo y periféricos se valida físicamente por familias de equipos.

## Compilar en Debian 13

Se recomiendan 12 GiB libres. La base usa debootstrap minbase para evitar paquetes de sistema innecesarios:

\`\`\`bash
sudo apt update
sudo apt install -y git live-build debootstrap xorriso squashfs-tools grub-pc-bin grub-efi-amd64-bin mtools dosfstools
git clone https://github.com/familiapimini-rgb/NOVAOS.git
cd NOVAOS
sudo ./scripts/build-iso.sh
\`\`\`

Salida: \`output/NOVAOS-1.0.0-amd64.iso\` y su suma SHA-256.

## Estado

Repositorio independiente de NOVA-AIO-Edition. GitHub Actions construye la ISO y comprueba el medio Live, el instalador, el sistema SquashFS, el escritorio NOVA, los controles de hardware, el menú y la pantalla de bloqueo configurada. El arranque gráfico con Plymouth, la experiencia interactiva del nuevo personalizador, el sonido de inicio, los dispositivos reales y el consumo de RAM requieren pruebas adicionales en equipos físicos antes de declarar estable la versión.

## Licencias

El código NOVA es original y se publica bajo MIT. Los paquetes de terceros conservan sus licencias y avisos. NOVA recrea patrones visuales de macOS/Cutefish sin copiar código privado, marcas ni recursos propietarios de Apple.


## Proyecto: visión, misión y público objetivo

NOVAOS existe para prolongar la vida útil de computadores modestos con un escritorio Linux gratuito, ligero, adaptable y moderno. Su misión es democratizar el acceso a la informática y reducir el reemplazo prematuro de hardware mediante reutilización, eficiencia y una experiencia amigable.


- **Dirigido a:** estudiantes, hogares, familias, pequeños negocios, técnicos reacondicionadores, personas que migran a Linux y entusiastas.
- **Usos:** navegación ligera, documentos, PDFs, tareas, gestión de archivos, multimedia compatible, conectividad y diagnóstico básico.
- **Visión:** un sistema donde la eficiencia no sacrifique belleza y donde la belleza no exija hardware costoso; con un ecosistema NOVA y NOVA AI opcional como posible evolución.
- **Principios:** ligereza, belleza funcional, accesibilidad, adaptabilidad, reutilización, transparencia y libertad.

La descripción extendida, visión, misión, objetivos, público, usos, filosofía, limitaciones y futuro de NOVA AI está en [docs/VISION-MISION-PUBLICO.md](docs/VISION-MISION-PUBLICO.md).

## Compatibilidad de hardware y controladores

NOVAOS incluye una base amplia de controladores del kernel Linux, firmware de Debian, microcódigos Intel/AMD, soporte gráfico Intel/AMD/NVIDIA/Nouveau, Wi-Fi y Bluetooth comunes, audio ALSA/PipeWire, y controladores de pantalla de respaldo VESA/FBDEV. Usa la detección automática del kernel (udev) y carga automática de módulos. La herramienta **NOVA Drivers** permite diagnosticar dispositivos, módulos y avisos de firmware.

**Nota:** no existe un controlador único que garantice compatibilidad con todas las PC. Algunos adaptadores Wi-Fi, GPU recientes, impresoras o dispositivos propietarios pueden requerir firmware adicional, Internet o instalación manual según el modelo. El driver propietario NVIDIA no se instala automáticamente.

<!-- NOVAOS hardware and photographic-wallpaper validation branch -->
