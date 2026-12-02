# NOVAOS 1.1.0 — Flow Native Preview

**Sistema operativo Linux Live e instalable, basado en Debian 13 Trixie.** NOVAOS adopta una arquitectura de escritorio nativa Wayland basada en el código abierto de LordOS, con el escritorio Flow integrado y adaptado como **NOVA Flow**.

Esta rama es la evolución nativa del prototipo X11 anterior. No es una capa web ni una distribución LordOS a la que solo se le cambió el fondo: el proyecto integra el motor de escritorio, adapta su tema Flow, incorpora identidad NOVA para el menú, dock, acceso, About y arranque, y construye una ISO NOVA independiente.

## Escritorio NOVA Flow

El escritorio conserva y adapta los componentes funcionales de Flow:

- **NOVA Dock:** dock flotante, ampliación de iconos, gestos, reordenamiento, indicadores y auto-ocultación.
- **NOVA Bar:** barra superior y menú de aplicaciones contextual.
- **NOVA Launcher:** lanzador a pantalla completa, búsqueda y acceso a aplicaciones.
- **NOVA Control Center:** controles rápidos y panel de configuración del escritorio.
- **NOVA Notification Center:** centro de notificaciones.
- **NOVA Windows:** marcos de ventanas, controles, movimiento, maximización, ajuste y animaciones.
- **NOVA Settings:** configuración de red, Bluetooth, sonido, pantalla, batería, energía, trackpad, apariencia y privacidad.
- **NOVA Access:** acceso y bloqueo adaptados a la marca NOVA.
- **NOVA Files:** gestor de archivos nativo, con pestañas y vistas.
- **NOVA System Information:** información del equipo, diagnóstico y monitorización.

El servidor gráfico nativo administra composición, superficies, entrada, foco y ventanas mediante Wayland. Las aplicaciones X11 compatibles se ejecutan mediante Xwayland; Openbox, Plank, Tint2 y Picom ya no constituyen el shell principal.

## Base técnica y procedencia

- Debian GNU/Linux 13 Trixie, amd64.
- Servidor de escritorio/compositor Wayland en C.
- Motor de interfaz basado en QuickJS y React.
- Tema Flow de LordOS como base real de los componentes de escritorio.
- Firmware y controladores Debian para familias comunes de gráficos, Wi-Fi, Bluetooth y audio.

Código de motor upstream: https://github.com/lordbasex/LordOS, fijado en el commit fdf0818c2bcafbe84e38b420507d60ce3326d619 dentro de vendor/upstream/lordos.

El código propio de LordOS está bajo MIT. NOVA conserva su aviso de copyright y la licencia upstream; cada componente de terceros mantiene su licencia individual. La licencia MIT del motor no convierte todo el sistema ni todos los paquetes en MIT. Consulta docs/NOVA-FLOW-IMPLEMENTATION.md, vendor/upstream/lordos/LICENSE y vendor/upstream/lordos/THIRD_PARTY.md.\n\nNOVAOS no instala ni activa el repositorio APT de LordOS. En esta preview, las actualizaciones del sistema permanecen vinculadas a los repositorios Debian configurados; un repositorio firmado propio de NOVAOS se añadirá solo cuando exista una infraestructura de publicación y verificación independiente.

Algunas rutas, nombres de binarios y servicios internos conservan identificadores upstream por compatibilidad durante esta primera integración. La identidad del sistema, el escritorio, la pantalla de acceso, el menú de arranque y los recursos visibles se adaptan a NOVAOS; no se presenta el código upstream como creado originalmente por NOVA.

## Construcción

La compilación nativa se realiza en Debian 13 Trixie amd64 con Node.js 22, dependencias de desarrollo Wayland/GPU/audio/vídeo, herramientas de empaquetado Debian, GRUB, debootstrap, SquashFS y xorriso.

Clona el repositorio con sus submódulos, cambia a novaos-flow-native y ejecuta:

    git clone --recurse-submodules https://github.com/familiapimini-rgb/NOVAOS.git
    cd NOVAOS
    git checkout novaos-flow-native
    ./scripts/build-novaos-native.sh

Salida prevista: output/NOVAOS-1.1.0-amd64.iso y su SHA-256. La ISO se limita a 3.5 GB para mantener compatibilidad con memorias USB de 4 GB.

GitHub Actions ejecuta la validación del código, compila el escritorio y el servidor nativo, construye la ISO y realiza inspección estática del medio antes de publicar una versión preliminar.

## Estado de validación

Esta rama está en fase **Preview**. La validación estática comprueba el medio ISO, las entradas BIOS/UEFI, el sistema SquashFS, el servidor Wayland, la sesión, los bundles NOVA Flow y NOVA Access. Eso no sustituye pruebas reales de arranque, instalación, aceleración gráfica, Wi-Fi, audio, Bluetooth, suspensión, batería, teclado/touchpad ni consumo de memoria.

El objetivo de pruebas físicas inicial es el HP All-in-One Ryzen/Vega y, posteriormente, otros equipos x86_64. No se declara compatibilidad universal por el solo hecho de incluir firmware o módulos del kernel.

## Filosofía NOVA

NOVAOS busca prolongar la vida útil de computadores modestos con un escritorio atractivo, fluido, eficiente, accesible y abierto. La interfaz no debe desaparecer en equipos con poca RAM: los efectos visuales se deben adaptar al hardware, conservando la barra, el Dock y la identidad NOVA.
