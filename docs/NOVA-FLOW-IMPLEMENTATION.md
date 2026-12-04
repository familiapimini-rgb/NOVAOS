# NOVAOS Flow — integración de la interfaz original

## Decisión de producto

NOVAOS conserva **la interfaz gráfica completa de LordOS Flow** como referencia de comportamiento y como código fuente de la capa visual. No se debe inventar una segunda interfaz NOVA, sustituir el escritorio por una maqueta, ni hacer una reimplementación parcial que solo se parezca.

La diferencia entre los productos no será un simple cambio de nombre. NOVAOS debe integrar esa interfaz sobre sus propios servicios, configuración de distribución, optimizaciones, gestión de hardware, perfiles de energía, seguridad, actualizaciones y, más adelante, NOVAAI. El escritorio debe seguir sintiéndose y comportándose como Flow, pero las funciones de sistema que atiende deben conectarse con la capa NOVAOS.

## Interfaz que debe mantenerse completa

El código fuente visual se toma del pin revisado:

- Upstream: https://github.com/lordbasex/LordOS
- Commit: `fdf0818c2bcafbe84e38b420507d60ce3326d619`
- Directorio: `vendor/upstream/lordos/themes/default`
- Licencia de código upstream: MIT; conservar avisos y licencias.

La integración mantiene, como un conjunto inseparable:

- **Gestor de ventanas y marcos:** ventanas nativas, movimiento, redimensionado, enfoque, maximizar, minimizar, restaurar, ajuste a bordes y menús de ventana.
- **Barra superior:** menú principal desplegable, menú de aplicación activa, menú de ventanas, indicadores de estado, reloj y accesos al panel rápido.
- **Dock:** posición, magnificación, indicadores de aplicaciones activas, arrastre y reordenamiento, menús contextuales y auto-ocultación.
- **Launchpad:** cuadrícula, búsqueda, categorías, lanzamiento y arrastre de aplicaciones al Dock.
- **Centro de control desplegable:** reproducción/Now Playing, volumen y selección de salida de audio, brillo cuando el dispositivo lo permite, Wi-Fi, Bluetooth, modo oscuro, transparencia, acento, Night Light, notificaciones y opciones del sistema.
- **Notificaciones y calendario:** panel contextual desde la barra superior, agrupación, acciones, historial y calendario.
- **Menús y submenús:** interacción de ratón y teclado, navegación, foco, atajos, estados y capas.
- **Finder/Archivos:** la aplicación Files upstream, con pestañas, iconos, lista, columnas, galería, vista previa, búsqueda, volúmenes, USB, red, papelera y operaciones de archivos.
- **Greeter y bloqueo:** mantener el protocolo y la composición de sesión; la marca de NOVAOS puede estar en el producto, pero no se reemplaza el comportamiento por una pantalla decorativa.

Los detalles de interacción deben provenir del componente original y no de una imitación superficial. El script `scripts/verify-flow-interface-parity.sh` comprueba que los componentes y controles críticos siguen presentes antes de compilar.

Además, el verificador compara byte por byte con el pin upstream el entry point, los tokens, la barra superior, el Dock, Launchpad, Notification Center, marcos de ventana y menús. El nombre y los recursos de NOVAOS se aplican a la identidad de distribución (arranque, greeter y About), no mediante una barra o Dock dibujados de nuevo. El Control Center conserva su estructura y controles; la lista corta de fondos se adapta a los cuatro degradados NOVA disponibles mientras se completa el catálogo propio.

## Qué puede cambiar NOVAOS

Las adaptaciones de NOVAOS se limitan a integración de producto y sistema:

1. Nombre y recursos propios de NOVAOS donde corresponda a la identidad de la distribución.
2. Integración de los controles Flow con los servicios reales de audio, brillo, Wi-Fi, Bluetooth, energía, notificaciones y pantalla.
3. Servicios nativos y ajustes de rendimiento propios, con perfiles térmicos/energéticos y políticas de memoria.
4. Paquetes, firmware, instalador, arranque, repositorios firmados, mantenimiento y actualizaciones de NOVAOS.
5. Aplicaciones propias o adaptadas, incluida NOVAAI cuando esté disponible.

No se deben reemplazar los componentes Flow por JSX paralelo, ni cambiar sus tokens, proporciones, animaciones, jerarquía de capas o comportamiento para imponer un rediseño NOVA. Cualquier variación visual debe ser solicitada expresamente, justificada por accesibilidad o necesaria por limitaciones reales del hardware, y validada con una comparación visual.

## Qué no significa

- No significa copiar la distribución completa de LordOS ni instalar sus repositorios.
- No significa atribuir a NOVAOS el código upstream: se conserva la licencia MIT, los avisos de copyright y el inventario de dependencias.
- No significa que cambiar el texto `LordOS` por `NOVAOS` ya sea una integración de NOVAOS.
- No significa que el motor y los servicios actuales ya sean una implementación NOVA independiente. La preview presente todavía utiliza el servidor, SDK y runtime nativos del pin upstream; separar y optimizar esa capa es trabajo de ingeniería pendiente, no algo que deba declararse terminado sin pruebas.

## Estado técnico y siguientes hitos

**Estado actual:** la rama compila el servidor nativo, SDK, runtime, aplicaciones y el tema Flow fijados en el submódulo, con adaptaciones de identidad y empaquetado de NOVAOS. La capa visual debe mantenerse fiel a Flow. El backend no debe anunciarse como reescrito desde cero por NOVAOS.

**Siguiente hito — integración NOVA real:**

1. Definir contratos estables entre Flow y los servicios del sistema: ventanas, entrada, audio/media, brillo, red, Bluetooth, batería, notificaciones y preferencias.
2. Implementar y medir servicios/optimizaciones NOVAOS detrás de esos contratos sin cambiar la UI.
3. Instrumentar arranque, RAM inactiva, uso de CPU/GPU, latencia de entrada, consumo energético y temperatura en equipos reales.
4. Ejecutar pruebas de regresión de cada control del panel rápido, ventanas, Dock, Launchpad y Archivos.
5. Mantener una comparación visual de referencia para detectar desviaciones accidentales de Flow.

La aceptación final exige paridad visual y funcional de Flow, servicios NOVAOS verificados y pruebas de hardware. Una compilación exitosa de la ISO por sí sola no demuestra esos tres puntos.
