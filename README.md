# NOVAOS 1.1.0 — Flow Native Preview

**Sistema operativo Linux Live e instalable basado en Debian 13 Trixie.** NOVAOS conserva el motor gráfico Wayland y las APIs nativas de LordOS como base técnica, pero el escritorio predeterminado **NOVA Flow** se compila desde componentes de interfaz propios de NOVAOS. LordOS Flow es la referencia visual y funcional para la paridad de la experiencia, no el shell que se renombra y distribuye.

Esta rama de reconstrucción corrige una desviación de la primera preview: el constructor anterior empaquetaba el entry point original de LordOS Flow y solo cambiaba algunos recursos de identidad. La nueva ruta compila `desktop/nova-theme/index.jsx` y sus componentes NOVA, y comprueba el resultado mediante la huella `NOVA_NATIVE_SHELL_1`. La ISO publicada anterior no se reemplaza hasta que esta ruta pase las pruebas.

## Escritorio NOVA Flow

La meta es conservar el diseño y comportamiento reconocibles de Flow —no una aproximación genérica— mientras el shell visible se mantiene como código NOVA:

- **NOVA Dock:** dock horizontal, auto-ocultación, magnificación, menús contextuales y reordenamiento mediante las APIs nativas del Dock.
- **NOVA Menu Bar:** barra superior, menús de aplicación y desplegable del sistema.
- **NOVA Launcher:** lanzador a pantalla completa con búsqueda y apertura real de aplicaciones.
- **NOVA Control Center:** controles nativos de volumen y salida PipeWire, brillo del panel, Wi-Fi, Bluetooth y Now Playing/MPRIS cuando el hardware o reproductor están disponibles.
- **NOVA Notification Center:** historial, acciones de notificación y No molestar.
- **NOVA Windows:** marcos, controles de ventana, foco, movimiento, maximización y snapping, conectados al gestor nativo.
- **NOVA Files:** se conserva la aplicación Files madura y sus operaciones de archivos; la integración visual y el acabado NOVA forman parte de la paridad pendiente.
- **NOVA Settings / NOVA Access:** configuración, acceso y bloqueo adaptados a la distribución.

Los controles no deben simular acciones: un deslizador de brillo solo aparece cuando existe un backlight que el sistema puede controlar; el audio, red y Bluetooth muestran el estado real de sus servicios.

## Base técnica y procedencia

- Debian GNU/Linux 13 Trixie, amd64.
- Servidor Wayland nativo, compositor, superficies, foco y gestor de ventanas.
- Motor de interfaz QuickJS/React y APIs del SDK nativo.
- Shell predeterminado compilado desde `desktop/nova-theme/`.
- Aplicaciones nativas existentes, incluido Files, conservadas cuando reutilizarlas evita reimplementar operaciones complejas y ya probadas.

Código base upstream: https://github.com/lordbasex/LordOS, fijado en el commit `fdf0818c2bcafbe84e38b420507d60ce3326d619` en `vendor/upstream/lordos`. El código MIT reutilizado conserva su atribución y licencia; cada dependencia de terceros mantiene su licencia individual. NOVAOS no habilita ni instala el repositorio APT de LordOS.

## Construcción

La compilación nativa se realiza en Debian 13 Trixie amd64 con Node.js 22, dependencias Wayland/GPU/audio/vídeo, herramientas Debian, GRUB, debootstrap, SquashFS y xorriso.

```bash
git clone --recurse-submodules https://github.com/familiapimini-rgb/NOVAOS.git
cd NOVAOS
git checkout novaos-native-ui-rebuild
./scripts/build-novaos-native.sh
```

Salida prevista: `output/NOVAOS-1.1.0-amd64.iso` y su SHA-256. La ISO publicada existente no se modifica mediante esta rama.

## Estado de validación

La reconstrucción está **en desarrollo y no está lista para instalarse como reemplazo de la ISO preview**. El código de shell nuevo ya incluye superficies NOVA para controles rápidos y notificaciones, y la compilación exige una huella específica del bundle. Antes de publicar se debe verificar el build de Actions, revisar el bundle resultante, completar paridad visual/funcional de menú, Dock, marcos y Files, y ejecutar QA estática y pruebas en VM.

Las pruebas físicas de arranque, GPU, Wi-Fi, audio, Bluetooth, suspensión, batería, teclado/touchpad y RAM siguen siendo independientes. No se declara compatibilidad física sin probar el equipo.

## Filosofía NOVA

NOVAOS busca prolongar la vida útil de computadores modestos con un escritorio reconocible, fluido, eficiente, accesible y abierto. Los efectos de cristal deben adaptarse a la GPU y memoria: transparencia y jerarquía visual sin blur global permanente ni animaciones que repinten todo el escritorio.