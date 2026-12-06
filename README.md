# NOVAOS 1.2.0 — Glass + Secure Boot Preview

**NOVAOS es un escritorio Linux propio, basado en Debian 13 Trixie y construido alrededor de un compositor Wayland nativo.** Su dirección visual combina tres referencias sin intentar clonar literalmente ninguna:

- **macOS:** composición limpia, barra superior contextual, Dock inferior, controles de ventana tipo semáforo, menús globales y jerarquía visual.
- **Cutefish:** ligereza, espacios amplios, superficies translúcidas, desenfoque delicado e integración visual coherente.
- **LordOS:** base nativa Wayland, gestor de ventanas, capas, gestos, Dock funcional, Launchpad, panel de control, notificaciones y aplicaciones nativas.

La capa visual se llama **NOVA Glass**: paleta NOVA, iconografía propia, transparencias, ventanas redondeadas y fondos originales. LordOS aporta una base técnica reutilizada y adaptada bajo sus licencias; no se instala su distribución ni se presenta su marca como NOVAOS.

## Escritorio NOVA Glass

- **Barra superior:** menú NOVA desplegable, aplicación activa, menús de ventana, indicadores, reloj y acceso al panel rápido.
- **Dock:** largo y horizontal, flotante, translúcido, con magnificación, indicadores, arrastre, reordenamiento, menús contextuales y auto-ocultación.
- **Gestor de ventanas:** movimiento, redimensionado, enfoque, minimizar, maximizar, restaurar, ajuste y controles de ventana estilo macOS.
- **Launchpad:** cuadrícula de aplicaciones, búsqueda, categorías y arrastre de aplicaciones al Dock.
- **Centro de control:** Now Playing, volumen y selección de salida, brillo cuando el equipo lo soporta, Wi-Fi, Bluetooth, modo oscuro, transparencia, acento, Night Light y otros controles.
- **Notificaciones y calendario:** panel desplegable desde la barra superior.
- **Archivos / Finder:** aplicación Files nativa con pestañas, iconos, lista, columnas, galería, vista previa, búsqueda, discos, USB, red y papelera.
- **Fondos NOVA:** aurora boreal, costa, Golden Gate y bosque, generados como recursos originales del proyecto.

Los controles se conectan a funciones del sistema. Brillo, Wi-Fi, Bluetooth o multimedia se muestran según los servicios y dispositivos que detecta el equipo; una opción no disponible no debe simular que funciona.

## Arquitectura y procedencia

- Debian GNU/Linux 13 Trixie, amd64.
- Servidor gráfico/compositor Wayland nativo.
- Runtime QuickJS/React y SDK.
- LordOS fijado al commit `fdf0818c2bcafbe84e38b420507d60ce3326d619` como base de código abierto para el compositor, el gestor de ventanas, la API del sistema y partes de la experiencia de escritorio.
- Tema NOVA Glass con tokens, fondos y adaptaciones de interfaz propios.
- Identidad NOVAOS, recursos de arranque y pantalla de acceso propios.

El código propio upstream de LordOS está bajo MIT. NOVAOS conserva los avisos de copyright y licencias, además del inventario de dependencias de terceros. Reutilizar código MIT no transfiere la marca LordOS ni convierte los demás paquetes en MIT. Consulta `docs/NOVA-FLOW-IMPLEMENTATION.md` y `vendor/upstream/lordos/THIRD_PARTY.md`.

NOVAOS no instala ni activa el repositorio APT de LordOS. Esta preview usa los repositorios Debian configurados. Un repositorio firmado propio de NOVAOS deberá publicarse y verificarse antes de habilitar actualizaciones independientes.

## Construcción

Clona el repositorio con sus submódulos, cambia a `novaos-flow-native` y construye en Debian 13 Trixie amd64:

    git clone --recurse-submodules https://github.com/familiapimini-rgb/NOVAOS.git
    cd NOVAOS
    git checkout novaos-secureboot-eac
    ./scripts/build-novaos-native.sh

La salida prevista es `output/NOVAOS-1.2.0-amd64.iso` y su SHA-256. Se mantiene un límite de 3.5 GB para poder usar memorias USB de 4 GB.

GitHub Actions genera los fondos NOVA, compila el tema y el servidor, verifica la integración visual/funcional, prepara Secure Boot y EAC Linux v2, construye la ISO e inspecciona el medio antes de publicar una preview.

## Centro de hardware NOVA

El Centro de hardware NOVA detecta CPU, GPU, Wi-Fi, Bluetooth, periféricos PCI/USB, módulos activos, BIOS/UEFI, TPM, sensores térmicos y ventiladores. Actualiza kernel firmado Debian desde Trixie Backports, firmware, microcódigo Intel y Mesa. Incluye límites PL1/PL2 Intel RAPL, memoria ZRAM y diagnóstico de caché; los ventiladores de portátiles permanecen bajo control del firmware cuando no existe PWM seguro. Consulta `docs/NOVA-HARDWARE-CENTER.md`.

## Gaming Linux

La edición de desarrollo `novaos-secureboot-eac` integra Secure Boot con claves Debian reconocidas, requisitos EAC Linux v2 y Steam Installer con bibliotecas Mesa/Vulkan de 32 bits para Steam/Proton. Fortnite depende además del Epic Games Launcher Linux y de que el equipo pase `sudo novaos-eac-check`; ni Fortnite ni Warframe se consideran validados hasta completar pruebas reales en hardware. Consulta `docs/NOVA-SECURE-BOOT-EAC.md`.

## Estado de validación

La QA automatizada comprueba BIOS/UEFI, ISO9660, SquashFS, sesión nativa, tema NOVA Glass, fondos originales y componentes clave del escritorio. La rama `novaos-secureboot-eac` añade la cadena UEFI firmada de Debian y la configuración base de EAC Linux v2; consulta `docs/NOVA-SECURE-BOOT-EAC.md`. La verificación de firmas en la ISO no sustituye un arranque físico con Secure Boot activado, pruebas de TPM medido, instalación, aceleración gráfica, Wi-Fi, audio, Bluetooth, suspensión, batería, teclado/touchpad, consumo de memoria ni la prueba real del servicio EAC.

El motor gráfico, SDK y runtime todavía parten de la base LordOS fijada; la capa NOVAOS aporta distribución, identidad e integración visual propias. La separación y optimización más profunda de servicios del sistema sigue siendo trabajo pendiente, al igual que la validación de hardware real. **NOVAAI está prevista como función futura y opcional.**

## Filosofía NOVA

NOVAOS busca prolongar la vida útil de computadores modestos con un escritorio bonito, fluido, accesible y eficiente. El diseño no debe desaparecer para ahorrar recursos: los efectos pueden adaptarse al hardware, manteniendo la estructura y la identidad del escritorio.
