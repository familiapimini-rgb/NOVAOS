# NOVA Glass — guía visual del escritorio

## Dirección visual

NOVA Glass es una identidad de escritorio Linux propia. Mezcla la limpieza y el orden de macOS, la sutileza translúcida de Cutefish y las capacidades nativas del escritorio Wayland utilizado como base técnica. No se busca una copia exacta de ninguna plataforma.

La experiencia debe sentirse luminosa, profunda, refinada y ligera: paneles de cristal localizados, transparencias reales cuando el compositor/GPU lo permiten, bordes finos, sombras contenidas, esquinas suaves y wallpaper con profundidad.

## Paleta

| Token | Oscuro | Claro | Uso |
|---|---|---|---|
| Fondo | `#101c2c` | `#f6faff` | Fondo y superficies base |
| Texto | `#f3f7fc` | `#182333` | Texto principal |
| Secundario | `rgba(226,235,247,.62)` | `rgba(39,55,75,.62)` | Texto de apoyo |
| Glass | `rgba(16,28,44,.56)` | `rgba(248,252,255,.66)` | Barra superior |
| Panel | `rgba(19,32,51,.74)` | `rgba(247,251,255,.78)` | Menús y paneles |
| Dock | `rgba(18,31,49,.48)` | `rgba(246,251,255,.56)` | Dock flotante |
| Borde | `rgba(224,240,255,.19)` | `rgba(36,70,105,.16)` | Contorno glass |
| Cian | `#69d9e9` | `#69d9e9` | Acento principal |
| Violeta | `#a894ff` | `#806be5` | Acento secundario |

El blur se aplica a cada superficie, no a una franja fija detrás del Dock. Si el hardware no admite composición avanzada, se conserva el contraste con una alternativa opaca/translúcida de bajo coste.

## Componentes

| Elemento | Tratamiento visual |
|---|---|
| Barra superior | Baja y transparente, menús a la izquierda, estado/reloj a la derecha, hairline inferior |
| Dock | Horizontal, largo, flotante, redondeado, auto-ocultable, magnificación suave |
| Ventanas | Controles rojo/amarillo/verde, título centrado, esquinas suaves y sombras ligeras |
| Menús | Superficie glass, borde fino, hover suave y submenús coherentes |
| Launchpad | Fondo de escritorio difuminado, buscador ancho, cuadrícula con aire |
| Centro de control | Panel translúcido con Now Playing, audio, brillo y radios de conectividad |
| Notificaciones | Panel independiente, calendario claro, acciones y agrupación |
| Finder/Files | Controles y barras con el mismo sistema de superficies que el resto |

## Fondos NOVA

Se generan cuatro fondos originales con sus miniaturas: aurora boreal sobre lago, costa tranquila, bahía de Golden Gate al atardecer y bosque al amanecer. Deben dejar zonas de contraste suficientes para los iconos, el Dock y la barra.

## Movimiento y eficiencia

- Hover de iconos y botones: 110–160 ms, sin saltos.
- Dock: aparición breve desde el borde, magnificación limitada y auto-ocultación al salir del área.
- Paneles: fade/scale sutiles, sin bloquear la interacción con otras ventanas.
- Minimizar/restaurar: animación hacia el Dock.
- Reducir movimiento: desactiva efectos decorativos sin perder información de estado.
- Ahorro de recursos: blur, sombras y animaciones pueden reducirse por perfil; no se elimina la estructura del escritorio.

## Calidad y aceptación

La apariencia debe probarse a la misma resolución y escala con ventanas abiertas, Dock oculto/visible, panel rápido desplegado, menús largos, notificaciones y varias aplicaciones. Cada control necesita funcionar con el servicio real correspondiente. La fluidez se mide en CPU/GPU/RAM y en hardware físico; no basta con que el bundle JSX compile.
