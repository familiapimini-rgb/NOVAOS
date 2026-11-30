# NOVAOS 1.0.0

**Sistema operativo Linux instalable y Live. No es una aplicación web.**

NOVAOS es un escritorio original inspirado visual y funcionalmente en macOS y Cutefish. Está diseñado para equipos antiguos que aún soporten x86_64, computadores modestos y hardware moderno.

## Requisito visual obligatorio

**TODAS las ediciones y perfiles tienen el mismo diseño glass:** barra superior translúcida, dock inferior translúcido con zoom, menú de inicio translúcido y superficies con sombras/desenfoque. Nunca se elimina el dock, la barra ni el efecto glass por tener poca RAM. Solo se ajusta la intensidad del blur para conservar fluidez: incluso NOVA Lite mantiene translucidez y zoom del dock.

NOVA implementa su propia identidad con software abierto. No instala macOS ni reutiliza el escritorio Cutefish como producto terminado.

## Objetivos de ingeniería

- ISO híbrida Live e instalable para BIOS heredado y UEFI x86_64 (amd64).
- Debian Installer disponible al arrancar y desde el menú principal glass del escritorio Live.
- Escritorio X11 mínimo: Openbox, Plank, Tint2, jgmenu y Picom.
- Meta de RAM para escritorio en reposo: **menos de 1 GiB**, con objetivo de diseño de 500–700 MiB. Esta cifra debe medirse en equipos reales; todavía no es un resultado certificado.
- Dock, barra y menú glass presentes en todos los perfiles.
- ISO objetivo <= 3.5 GB para memorias USB de 4 GB.
- Español Colombia y America/Bogota como valores iniciales.
- GPS/ubicación cuando hay receptor compatible y se configura gpsd.

## Escritorio NOVA

- **NOVA Bar:** barra superior glass con menú, ventanas abiertas, bandeja, música MPRIS, volumen, brillo, batería y reloj.
- **NOVA Dock:** dock glass centrado, zoom, lanzadores y ocultación inteligente.
- **NOVA Menu:** menú glass con Finder, Browser, Settings, Terminal, Location, instalador NOVAOS y Power.
- **NOVA Finder:** gestor de archivos ligero basado en PCManFM.
- **NOVA Browser:** NetSurf predeterminado para reducir memoria y espacio. Algunas webs modernas pueden no funcionar plenamente; Firefox ESR puede instalarse en equipos con RAM suficiente.
- **NOVA Location:** lectura de GPS con receptor compatible y gpsd configurado.
- **NOVA Settings:** red, Bluetooth, audio, pantalla, apariencia, ubicación y actualizaciones.
- **NOVA Lock / Power:** bloquear, suspender, cerrar sesión, reiniciar y apagar.

## Perfiles de hardware

| RAM | Perfil | Apariencia glass |
|---:|---|---|
| 1–1.9 GiB | Lite | Translucidez siempre activa, blur mínimo, dock con zoom |
| 2–3.9 GiB | Standard | Translucidez y blur moderado, dock con zoom |
| 4–7.9 GiB | Plus | Glass con blur y sombras moderadas |
| 8 GiB o más | Max | Glass con blur más amplio y animaciones más fluidas |

La cifra de RAM se medirá después de iniciar sesión, en reposo y sin navegador abierto. Una web moderna, vídeo o videollamada puede superar 1 GiB incluso en un sistema base ligero.

## Arquitectura inicial

Debian 13 Trixie amd64 + Xorg + Openbox. Plank dibuja el dock con zoom/ocultación; Tint2 dibuja la barra superior; jgmenu aporta el menú glass; Picom compone transparencia y blur. El fondo vectorial NOVA se rasteriza a PNG y se comparte entre la sesión y el greeter LightDM. PCManFM es la base de Finder y NetSurf el navegador de bajo consumo.

## Compatibilidad

La primera ISO es amd64; no arranca en CPUs exclusivamente de 32 bits. Los equipos antiguos que sí soportan x86_64 pueden probar esta edición. Una edición Legacy i386 requiere una base Debian distinta y se mantendrá separada. El soporte Wi-Fi, vídeo, audio, cámara, suspensión y periféricos se valida físicamente por familias de equipos.

## Compilar en Debian 13

Se recomiendan 12 GiB libres. La base usa debootstrap minbase para evitar paquetes de sistema innecesarios:

```bash
sudo apt update
sudo apt install -y git live-build debootstrap xorriso squashfs-tools grub-pc-bin grub-efi-amd64-bin mtools dosfstools
git clone https://github.com/familiapimini-rgb/NOVAOS.git
cd NOVAOS
sudo ./scripts/build-iso.sh
```

Salida: `output/NOVAOS-1.0.0-amd64.iso` y su suma SHA-256.

## Estado

Repositorio independiente de `NOVA-AIO-Edition`. GitHub Actions construye la ISO y comprueba el medio Live, el instalador, el sistema SquashFS y los archivos NOVA. El arranque gráfico, los efectos glass y el consumo de RAM requieren pruebas adicionales en equipos reales antes de declarar estable la versión.

## Licencias

El código NOVA es original y se publica bajo MIT. Los paquetes de terceros conservan sus licencias y avisos. NOVA recrea patrones visuales de macOS/Cutefish sin copiar código privado, marcas ni recursos propietarios de Apple.
