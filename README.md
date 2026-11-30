# NOVAOS 1.0.0

**Un sistema operativo Linux instalable y Live, no una aplicación web.**

NOVAOS busca llevar una experiencia de escritorio inspirada en macOS y Cutefish a equipos de gama baja, media, alta y muy alta, incluidos ordenadores antiguos compatibles con la arquitectura de la edición correspondiente.

## Objetivo principal

- Sistema base mínimo Debian 13 Trixie amd64.
- Escritorio NOVA propio, modular y ligero.
- Meta de memoria en reposo: **menos de 1 GiB**, con un objetivo de ingeniería de 350–500 MiB después de iniciar sesión en un equipo de referencia de 1 GiB. Es una meta por medir, no una cifra certificada.
- ISO híbrida Live que arranca en BIOS heredado y UEFI e incluye instalador de Debian en modo texto para copiar el sistema Live al disco.
- Límite inicial de ISO: 3.5 GB para permitir el uso de memorias USB de 4 GB.
- Perfil visual adaptable: transparencia, blur, animaciones y magnificación solo cuando el hardware lo soporte; modo ligero sin efectos cuando la RAM o la GPU sean limitadas.
- Español (Colombia) como idioma y zona horaria inicial, con selección regional configurable.

## Experiencia NOVA

La identidad visual se implementa con recursos y código de NOVA; no se distribuyen binarios de macOS ni recursos propietarios de Apple.

- **NOVA Bar:** barra superior con menú del sistema, hora, audio, brillo, red, batería, Bluetooth y controles multimedia.
- **NOVA Dock:** dock inferior centrado, lanzadores, aplicaciones abiertas y ocultación inteligente. La magnificación y el blur son opcionales.
- **NOVA Menu:** menú del sistema con aplicaciones, ajustes, bloquear, cerrar sesión, suspender, reiniciar y apagar.
- **NOVA Finder:** gestor de archivos ligero basado inicialmente en PCManFM, con integración e identidad NOVA.
- **NOVA Browser:** navegador seleccionado según el perfil de memoria.
- **NOVA Location:** ubicación/GPS únicamente cuando existe hardware compatible y el usuario habilita el permiso.
- **NOVA Control Center:** controles de pantalla, red, audio, energía, Bluetooth y accesibilidad.
- **NOVA Lock:** bloqueo de sesión con contraseña; no se activa autologin en una instalación normal.

## Arquitectura inicial

La primera edición prioriza compatibilidad con equipos antiguos mediante Xorg + Openbox. Es una base de ventana ligera y conocida, no un escritorio completo preinstalado. NOVA aporta los paneles, dock, menú, configuración y servicios de integración. Las capas de efectos son opcionales.

### Perfiles adaptativos

| RAM detectada | Perfil | Comportamiento |
|---|---|---|
| 1–1.9 GiB | NOVA Lite | Sin blur ni animaciones pesadas; NetSurf como navegador ligero; zram habilitado |
| 2–3.9 GiB | NOVA Standard | Firefox ESR disponible; efectos discretos según GPU; zram |
| 4–7.9 GiB | NOVA Plus | Dock con magnificación y transparencia opcional; Firefox ESR |
| 8 GiB o más | NOVA Max | Efectos completos opcionales y más servicios de integración |

El límite inferior de la edición amd64 es 1 GiB de RAM como objetivo de uso básico, no una garantía para abrir sitios modernos pesados. Un navegador y una página compleja pueden necesitar más memoria que el escritorio en reposo.

### Navegador

NetSurf es el navegador predeterminado en NOVA Lite por su tamaño y huella reducida; su compatibilidad con sitios web modernos es limitada. Firefox ESR será el navegador predeterminado en perfiles con 2 GiB o más, priorizando compatibilidad actual. La detección se realiza al iniciar sesión y el usuario puede cambiar la preferencia.

## Compatibilidad: límites honestos

La primera ISO es **amd64**. Debian 13 ya no ofrece kernel ni instalador i386 como arquitectura de instalación autónoma; i386 queda para ejecutar software de 32 bits sobre CPU amd64. Por eso, los equipos de 32 bits sin soporte amd64 necesitarán una edición Legacy separada basada en una generación de Debian que aún soporte esa arquitectura. No se afirmará que una ISO amd64 sirve para procesadores exclusivamente de 32 bits.

El soporte para GPU, Wi-Fi, audio, cámara, suspensión, BIOS/UEFI y periféricos se valida por familias y por equipo físico. No existe compatibilidad universal automática.

## Construir la ISO

En Debian 13 amd64, con al menos 12 GiB libres:

```bash
sudo apt update
sudo apt install -y live-build debootstrap xorriso squashfs-tools grub-pc-bin grub-efi-amd64-bin mtools dosfstools
git clone https://github.com/familiapimini-rgb/NOVAOS.git
cd NOVAOS
sudo ./scripts/build-iso.sh
```

El resultado será `output/NOVAOS-1.0.0-amd64.iso` y su suma SHA-256. La compilación CI revisa el catálogo de arranque, SquashFS, los paquetes, archivos NOVA y el tamaño de la ISO. La prueba gráfica y de hardware se hace en los equipos reales después de descargarla.

## Estado del proyecto

Este repositorio inicia el desarrollo independiente de NOVAOS. No reutiliza el constructor experimental del repositorio privado `NOVA-AIO-Edition`. La primera entrega es una base de construcción y arquitectura; no debe confundirse con una ISO final hasta que GitHub Actions haya generado y validado un artefacto descargable y se haya probado el Live en hardware.

## Licencias

NOVAOS tendrá código propio bajo una licencia abierta. Cada componente de terceros conserva su licencia y avisos originales. Cutefish publica código de escritorio bajo licencias abiertas, incluido BSD-3-Clause en varios componentes; cada repositorio debe revisarse individualmente. El código fuente de macOS no es una base pública que NOVAOS pueda copiar: se implementan comportamientos e ideas de interfaz de forma independiente, sin código, marcas, iconos ni fondos propietarios de Apple.
