# NOVAOS — arquitectura del escritorio Glass

## Objetivo de diseño

NOVAOS debe sentirse como un escritorio Linux propio inspirado en la composición de macOS, la ligereza/translucidez de Cutefish y las capacidades técnicas nativas de LordOS. No se busca un clon literal ni un cambio superficial de logotipo.

El resultado es **NOVA Glass**: lenguaje visual original de NOVAOS sobre una base gráfica Wayland nativa, con componentes y servicios integrados de manera coherente.

## Referencias de diseño

| Referencia | Qué aporta a NOVAOS |
|---|---|
| macOS | Barra superior contextual, Dock inferior, menús globales, controles de ventana rojo/amarillo/verde, Launchpad, jerarquía limpia y movimientos suaves |
| Cutefish | Minimalismo, superficies ligeras, espacios, translucidez, blur, paneles y wallpaper de naturaleza |
| LordOS | Compositor Wayland, gestor de ventanas, capas, API de escritorio, Dock/gestos nativos, Control Center, notificaciones y aplicaciones |

Las referencias describen principios de diseño. NOVAOS mantiene iconos, paleta, fondos, marca, disposición y ajustes propios.

## Capas técnicas

1. **NOVA Glass UI:** tokens, recursos, fondos, barra, Dock, menú, Launchpad, panel rápido, ventanas y estilos compartidos.
2. **Integración NOVAOS:** adaptadores y configuración para audio, multimedia, brillo, conectividad, energía, almacenamiento, seguridad y mantenimiento.
3. **Motor gráfico nativo:** compositor Wayland, superficies, capas, foco, entrada y gestión de ventanas.
4. **Base Linux:** Debian 13 Trixie, kernel, firmware, servicios y paquetes.

El motor y parte del runtime de la preview provienen del repositorio abierto LordOS fijado a `fdf0818c2bcafbe84e38b420507d60ce3326d619`. NOVAOS mantiene su propia capa visual y de distribución sobre esa base y conserva los avisos de licencia. No se debe declarar que el motor completo fue reescrito por NOVAOS.

## Componentes visibles

- **Barra superior:** menú NOVA y menús contextuales, estado, reloj, notificaciones y panel rápido.
- **Dock glass:** flotante, largo, auto-ocultable, magnificado, con indicadores de tareas, arrastre y reordenamiento.
- **Ventanas:** controles estilo semáforo, esquinas redondeadas, sombreado suave, movimiento, redimensionado, enfoque y ajuste.
- **Launchpad:** búsqueda, categorías y cuadrícula.
- **Centro de control:** Now Playing, volumen, salidas, brillo, Wi-Fi, Bluetooth, apariencia y funciones del dispositivo.
- **Notificaciones/calendario:** superficies desplegables con acciones.
- **Finder / Archivos:** Files nativo, pestañas, distintas vistas, Quick Look, USB, discos, red y papelera.
- **Fondos:** cuatro escenas originales NOVA: aurora, costa, Golden Gate y bosque.

## Sistema e integración

La interfaz no debe mostrar controles ficticios:

- Audio y reproducción: PipeWire/WirePlumber, salidas, volumen y estado multimedia.
- Pantalla: backlight, resoluciones, escalado y Night Light cuando haya soporte.
- Red: NetworkManager o adaptador equivalente, Wi-Fi, Ethernet y Bluetooth.
- Energía: batería, suspensión y perfiles energéticos/térmicos cuando el hardware lo permita.
- Almacenamiento: discos, USB, montaje, expulsión y papelera.
- Seguridad/mantenimiento: servicios mínimos, actualizaciones firmadas, diagnóstico y registros.
- NOVAAI: futura función opcional, aislada para no afectar la sesión básica.

Los controles deben reflejar el estado real del sistema y deshabilitarse o explicar la limitación cuando un dispositivo no soporte una función.

## Rendimiento verificable

El objetivo de eficiencia debe medirse en equipos reales:

- tiempo de arranque hasta escritorio utilizable;
- RAM en reposo tras estabilizar la sesión;
- CPU/GPU durante composición, Dock y paneles;
- latencia de teclado/puntero;
- consumo en reposo y reproducción;
- temperatura, ventiladores y suspensión/reanudación;
- rendimiento en HDD y SSD.

Blur, animación y otros efectos podrán reducirse en hardware limitado o por preferencia del usuario. La barra, Dock, ventanas y estructura visual seguirán disponibles. No se publicarán cifras como resultados medidos sin registros repetibles.

## Estado actual

La preview compila el servidor Wayland, SDK/runtime y aplicaciones desde la base upstream fijada, con NOVA Glass, fondos e identidad NOVAOS propios. La capa de servicios y optimizaciones de bajo nivel de NOVAOS aún debe separarse más y validarse. La QA estática de la ISO no garantiza compatibilidad de GPU, Wi-Fi, audio, Bluetooth, suspensión ni consumo en cada computador.

## Regla de cambios

Toda modificación de diseño debe mantener accesibilidad, comportamiento nativo y coherencia visual. Cualquier cambio de compositor, Dock, ventana o panel requiere prueba de interacción, revisión de la jerarquía de capas y verificación de rendimiento.
