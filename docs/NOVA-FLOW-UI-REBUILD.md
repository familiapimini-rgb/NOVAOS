# NOVA Flow — reconstrucción independiente de la interfaz

**Estado:** especificación de trabajo para la rama `novaos-native-ui-rebuild`.

## Decisión central

NOVAOS debe ofrecer la experiencia visual y funcional de LordOS Flow como referencia de interfaz, pero su shell debe estar implementado y mantenido como NOVA. La meta no es copiar una distribución, cambiar su nombre ni reemplazar unos pocos logotipos. Tampoco es hacer una interfaz genérica que solo recuerde vagamente a Flow.

La paridad buscada incluye composición, proporciones, jerarquía visual, menús, estados, animaciones y comportamiento de las partes del escritorio que el usuario ve y utiliza. La implementación debe apoyarse en las APIs nativas del motor Wayland/SDK, con código NOVA selectivo y optimizado.

## Qué se conserva como base técnica

- Debian 13 Trixie y su sistema de paquetes.
- El servidor y compositor Wayland, superficies, capas, entrada, foco y composición.
- El gestor de ventanas nativo, snapping, maximización, movimiento, minimización y soporte Xwayland.
- Las APIs nativas del SDK para ventanas, capas, menús, notificaciones, audio, backlight, red, Bluetooth, MPRIS y aplicaciones.
- La aplicación Files/Finder y sus operaciones de archivos, volúmenes, pestañas, vistas, búsqueda y Quick Look, integrándola visualmente con NOVA sin reescribir operaciones maduras sin necesidad.

La base upstream debe permanecer identificada y sus licencias/avisos MIT y de terceros deben conservarse. No se instalará LordOS como distribución ni se habilitará su repositorio APT.

## Qué debe implementar NOVA

Los componentes de shell se mantienen en `desktop/nova-theme/` y el constructor debe empaquetar ese árbol como tema predeterminado.

| Componente NOVA | Paridad de interfaz y función requerida |
|---|---|
| Menu Bar | Barra superior contextual, menú de sistema, menús de aplicación, estado, reloj y accesos rápidos |
| Menús | Contextuales, desplegables, submenús, navegación de teclado, estados y cierre correcto |
| Dock | Posición inferior predeterminada, auto-ocultación, magnificación, indicadores, menú contextual, fijar/reordenar y animación |
| Launcher | Cuadrícula de aplicaciones, búsqueda, categorías y apertura real de aplicaciones |
| Control Center | Panel rápido desplegable para audio, volumen, salida, brillo, Wi-Fi, Bluetooth, energía y estados |
| Now Playing | Carátula, título, artista, progreso y controles reales MPRIS/Media, cuando exista un reproductor |
| Notification Center | Notificaciones, historial, acciones, No molestar, reloj/calendario |
| Window chrome | Controles, título, enfoque, menús y geometría; conectado al gestor nativo |
| Finder / Files | Presentación integrada con tokens NOVA, sin perder pestañas, vistas, columnas, búsqueda, preview, papelera y unidades |
| Settings | Mismo lenguaje visual; los controles rápidos no deben ser enlaces vacíos que sustituyan a acciones directas |

## Rendimiento y adaptación

- Los movimientos de ventanas y la composición permanecen en el servidor nativo, no en una animación JavaScript que repinte todo el escritorio.
- Los cambios de reloj, título y puntero no deben forzar rerender de todas las ventanas y paneles.
- Cada componente se suscribe solo al estado que consume; Dock, barra, menús, controles y notificaciones actualizan sus propias superficies.
- El blur se limita al Dock, barra y paneles. Nunca debe haber una banda borrosa permanente en todo el borde inferior.
- Los efectos se adaptan a GPU y memoria disponibles; el modo ligero conserva jerarquía visual, legibilidad y transparencia segura.
- Se miden memoria en reposo, CPU en reposo, latencia de apertura, movimiento, foco, scroll y animaciones con ventanas reales.

## Hallazgo técnico en la compilación anterior

La rama previa ejecutaba `scripts/build-nova-theme.sh`, que llamaba a `scripts/prepare-novaos-flow.py`, copiaba solo `theme.json` y `tokens.js` y compilaba el `themes/default/index.jsx` y los componentes Flow del submódulo. El archivo `desktop/nova-theme/index.jsx` no era la entrada del bundle final. Por tanto, la ISO resultante seguía usando el shell visual upstream con sustituciones limitadas de identidad.

Esta ruta no cumple la decisión central. La reconstrucción debe corregirla: el punto de entrada del tema final será `desktop/nova-theme/index.jsx`; los componentes de shell NOVA se compilarán desde su propio directorio. El empaquetador debe fallar si vuelve a incluir el entry point o los componentes visuales `themes/default` de LordOS en el bundle NOVA.

## Criterios de aceptación verificables

1. El constructor instala y compila `desktop/nova-theme/index.jsx` como entrada real del shell.
2. El bundle final contiene componentes NOVA para barra, Dock, menús, Launcher, Control Center, Now Playing, notificaciones y marcos.
3. El bundle final no contiene `themes/default/index.jsx` ni los componentes visuales originales de Flow como shell activo.
4. El Dock puede ocultarse/mostrarse, magnificar y responder al menú contextual sin repintar el escritorio completo.
5. El panel de música recibe el estado de reproductores reales y permite play/pause/next/previous según las capacidades anunciadas.
6. Volumen cambia el sink activo de PipeWire y muestra mute/nivel/salida; brillo cambia backlight real cuando el dispositivo lo permite.
7. Wi-Fi, Bluetooth y energía reflejan el estado real del hardware/servicios; no simulan estados ni éxito.
8. Las ventanas mantienen foco correcto, movimiento nativo, maximización, snapping y orden de capas.
9. Finder/Files mantiene sus funciones y las pruebas de navegación, búsqueda, pestañas, Quick Look, papelera y unidades.
10. La ISO y el checklist separan QA estática, pruebas en VM y pruebas físicas. No se declara hardware probado sin conectarlo.

## Referencia visual y licencias

Las capturas/documentación de LordOS Flow se utilizan como referencia de paridad de interfaz. La procedencia del motor y de cualquier código upstream reutilizado se declara. Se conservan todos los avisos de copyright y licencias aplicables. La identidad visual NOVA (nombre, marca, fondos y recursos propios) sigue siendo de NOVAOS; no se redistribuyen logotipos o arte de marca de LordOS como si fueran recursos NOVA.

## No hacer

- No limitar el trabajo a cambiar textos, logotipos, fondos, nombres visibles o colores.
- No compilar el tema Flow completo y llamarlo NOVA Flow.
- No reemplazar el Control Center por una lista genérica de enlaces a Settings.
- No colocar controles de volumen/brillo/música decorativos o sin conexión a sus APIs.
- No reintroducir Openbox, Plank, Tint2 o Picom como shell principal.
- No publicar una ISO solo porque la validación de estructura ISO/SquashFS haya pasado.
