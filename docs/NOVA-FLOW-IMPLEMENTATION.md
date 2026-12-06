# NOVAOS Glass — integración visual y técnica

## Concepto

NOVAOS no pretende ser una copia exacta de LordOS. Su escritorio propio combina tres referencias:

- **macOS:** barra superior contextual, menús globales, Dock, Launchpad y controles de ventana.
- **Cutefish:** minimalismo, transparencia, blur, espacios limpios y estética de naturaleza.
- **LordOS:** base Wayland nativa, gestor de ventanas, capas, entrada, Dock funcional, panel rápido y aplicaciones del sistema.

La capa visual se denomina **NOVA Glass** y conserva identidad, recursos, wallpaper, paleta, formas y adaptaciones originales de NOVAOS.

## Base reutilizada

- Repositorio de código abierto: https://github.com/lordbasex/LordOS
- Commit fijado: `fdf0818c2bcafbe84e38b420507d60ce3326d619`
- Base de distribución: Debian GNU/Linux 13 Trixie amd64.
- Servidor/SDK/runtime: compositor Wayland nativo, QuickJS y React.
- Licencia del código propio upstream: MIT. Se conservan las licencias de terceros y avisos originales.

La base upstream aporta funcionalidad probada y un modelo unificado para ventanas, capas y entrada. NOVAOS no redistribuye LordOS como distribución ni utiliza su nombre, logotipo, mascota o fondos promocionales como marca propia.

## Experiencia NOVA Glass

La implementación integra:

1. **Barra superior:** menú NOVA, aplicación activa, indicadores, reloj, notificaciones y panel rápido.
2. **Dock:** largo, plano, flotante y translúcido, con magnificación, auto-ocultación, estado de aplicaciones y drag & drop.
3. **Ventanas:** semáforo macOS, esquinas suaves, título centrado, sombra, foco, movimiento, redimensionado y ajuste.
4. **Launchpad:** lanzador, búsqueda, categorías y posibilidad de fijar apps al Dock.
5. **Centro de control:** Now Playing, volumen, salida de audio, brillo, Wi-Fi, Bluetooth, modo oscuro, transparencia y otros controles.
6. **Notification Center:** notificaciones, calendario y acciones.
7. **Finder / Files:** pestañas, vistas de iconos/lista/columnas/galería, vista previa, discos, USB, red y papelera.
8. **NOVA Access:** greeter con protocolo nativo de sesión y marca NOVAOS.
9. **Fondos:** escenas originales generadas por el proyecto: Aurora Lake, Quiet Coast, Golden Gate y Forest Dawn.

Los recursos de fondos se generan en cada compilación mediante `scripts/generate-nova-wallpapers.py`; no se copian imágenes promocionales de LordOS.

## Separación entre interfaz y sistema

NOVA Glass se ocupa de la presentación y las interacciones. Las acciones de red, sonido, multimedia, brillo, energía, discos y notificaciones deben llegar a servicios reales del sistema. Una función que dependa de hardware ausente debe reflejar esa ausencia, nunca simular un cambio de estado.

La preview todavía usa el motor, SDK y runtime de la base upstream. La integración de servicios y optimizaciones propias NOVAOS es una fase abierta: se completará con adaptadores, pruebas de hardware y mediciones repetibles. NOVAAI es un objetivo futuro y opcional, no una función que deba ralentizar la sesión.

## Construcción y validación

- `scripts/generate-nova-wallpapers.py`: genera fondos y miniaturas.
- `scripts/prepare-novaos-flow.py`: prepara el motor upstream con recursos y estilo NOVAOS.
- `scripts/build-nova-theme.sh`: compila NOVA Glass y NOVA Access.
- `scripts/verify-flow-interface-parity.sh`: verifica componentes nativos y adaptaciones Glass.
- `scripts/test-novaos-native-iso.sh`: prueba la ISO resultante, BIOS/UEFI, SquashFS, tema y recursos.

La QA estática no equivale a prueba física. GPU, Wi-Fi, audio, Bluetooth, suspensión, teclado/touchpad y consumo RAM requieren validación en equipos reales.
