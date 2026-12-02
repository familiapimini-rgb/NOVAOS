# NOVA Glass — especificación visual del escritorio

Este documento define el aspecto y la interacción de NOVA. No es una copia del tema Flow ni un
volcado de sus recursos. Los valores son la primera especificación del tema; se ajustarán con
capturas y pruebas de rendimiento una vez que el servidor Wayland esté funcionando.

## Dirección visual

NOVA mezcla tres ideas: la claridad de un escritorio moderno, la ligereza visual de Cutefish y un
material translúcido propio. Se usan fotografías reales de naturaleza con profundidad y luz suave,
no fondos ilustrados por defecto. Las superficies transparentes deben ser locales a cada
componente; nunca se mostrará una franja borrosa ocupando toda la parte inferior detrás del Dock.

## Paleta inicial

| Token | Oscuro | Claro | Uso |
|---|---|---|---|
| Fondo base | `#101722` | `#e9eef4` | Color de seguridad bajo el wallpaper |
| Texto | `#f5f7fb` | `#1c2633` | Texto principal |
| Texto secundario | `#aab6c5` | `#667488` | Etiquetas y estado |
| Glass | `rgba(20, 31, 46, .68)` | `rgba(247, 250, 255, .68)` | Dock, barra y paneles |
| Borde glass | `rgba(255,255,255,.18)` | `rgba(255,255,255,.72)` | Contorno fino |
| Cian NOVA | `#70d9e8` | `#167f99` | Acción/estado seleccionado |
| Violeta NOVA | `#a89aff` | `#6654c8` | Acento secundario |
| Separador | `rgba(255,255,255,.12)` | `rgba(22,38,56,.12)` | Hairlines |

El desenfoque es un efecto del compositor sobre lo que hay detrás del panel. Una opacidad fija sin
blur no se anunciará como glass real. En GPU sin capacidad, el sistema mantendrá contraste y
translucidez segura con una alternativa de menor coste.

## Medidas e interacción

| Elemento | Primera medida | Comportamiento |
|---|---:|---|
| Barra superior | 30–32 px | Glass a lo ancho; menú, aplicación activa, reloj y estado |
| Dock | 58–66 px de alto | Centrado, ancho, flotante, 12–16 px sobre el borde inferior |
| Icono del Dock | 44–48 px | Magnificación suave, tope inicial 1.25× |
| Launcher | Panel grande centrado o pantalla completa | Buscador arriba, cuadrícula de aplicaciones, categorías |
| Menú contextual | 240–280 px de ancho | Aparece junto al elemento, cambia el lado si no hay espacio |
| Panel de control | 330–370 px de ancho | Se ancla a la barra; no desplaza el Dock |
| Marco de ventana | 40–44 px | Botones a la izquierda, nombre centrado, controles a la derecha |
| Radio de ventana | 12–16 px | Se reduce a cero en pantalla completa y estados acoplados |
| Notificaciones | 330–360 px | Apiladas, con acciones y agrupación por aplicación |

## Animaciones

- Hover de iconos: 110–150 ms, con una curva suave.
- Magnificación del Dock: basada en distancia al puntero, sin saltos de tamaño.
- Ocultar/mostrar Dock: 170–220 ms; aparece al tocar el borde y permanece abierto mientras
  interactuamos con su superficie, un menú o un arrastre.
- Menús y paneles: entrada 150–190 ms, salida 110–150 ms; escala muy discreta y opacidad.
- Minimizar/restaurar: 220–280 ms entre marco y destino del Dock.
- Cambio de escritorio: 180–260 ms, con transición lateral corta.
- Reducir movimiento: elimina animaciones decorativas y conserva las de estado necesarias.

La animación del movimiento de ventanas debe ejecutarse en el servidor/compositor. No se hará
redibujando el escritorio completo desde JavaScript por cada movimiento del mouse.

## Orden de capas e interacción

La jerarquía visual y la jerarquía de clics tienen que coincidir:

1. escritorio y wallpaper;
2. ventanas y sus marcos;
3. barra y Dock;
4. menús y submenús;
5. control center y centro de notificaciones;
6. diálogos y hojas modales;
7. avisos/indicadores del sistema.

El orden final puede variar en captura de pantalla, pantalla de bloqueo o superficies protegidas,
pero nunca podrá quedar un menú visualmente encima de una ventana mientras los clics se entregan a
la ventana de abajo.

## Archivos, menús y botones

- Finder tendrá iconos, lista, columnas y galería; preview con barra espaciadora; navegación por
  ruta, pestañas, discos, USB y papelera.
- Los menús soportarán teclado, submenús, estados checked/disabled/destructive, navegación
  direccional y cierre por Escape/clic exterior.
- Los botones usarán alturas y radios consistentes, estados hover/pressed/disabled/focus, foco de
  teclado visible y tooltips para iconos sin etiqueta.
- Los controles del sistema tendrán el mismo estilo que los de NOVA Settings; no serán ventanas
  YAD sueltas.

## Fondos

El wallpaper predeterminado será una fotografía real de montaña/lago o bosque con composición
espacial suficiente para que Dock y barra sigan legibles. Habrá alternativas de bosque, costa y
Golden Gate; NOVA solo redistribuirá fotos con licencia compatible y mantendrá los metadatos y
atribuciones que exija cada fuente.
