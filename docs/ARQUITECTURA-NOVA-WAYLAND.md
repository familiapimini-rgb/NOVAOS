# NOVAOS — arquitectura Flow sobre servicios NOVAOS

## Objetivo

Conservar la interfaz completa de LordOS Flow —incluidos sus componentes visuales, gestor de ventanas, menús, barra, Dock, Launchpad, panel de control, notificaciones y aplicación Files— y conectar sus acciones a una capa de sistema NOVAOS optimizada.

La interfaz y el sistema son capas distintas:

1. **Capa de experiencia Flow:** presentación, disposición, animaciones e interacción. Debe mantenerse fiel al Flow upstream fijado.
2. **Capa de integración NOVAOS:** contratos/adaptadores que conectan los controles gráficos con servicios de sistema.
3. **Capa de sistema NOVAOS:** hardware, red, sonido, brillo, energía, procesos, seguridad, almacenamiento, actualizaciones, telemetría y optimizaciones.
4. **Base Debian:** Debian 13 Trixie amd64, firmware y paquetes base.

La reutilización de código Flow se hace respetando la licencia MIT y los avisos de terceros. No se redistribuyen marcas, mascotas ni materiales promocionales upstream como identidad de NOVAOS.

## Fuente de la interfaz

- Repositorio: https://github.com/lordbasex/LordOS
- Commit fijo: `fdf0818c2bcafbe84e38b420507d60ce3326d619`
- Tema principal: `themes/default`
- Aplicación de archivos: `apps/files`
- Runtime/SDK actuales: `runtime/` y `sdk/`

El pin es deliberado. No se debe seguir una rama flotante. Cualquier actualización requiere comparar código, avisos de licencia, comportamiento e interfaz.

## Componentes Flow que no se deben sustituir

| Componente | Función que se conserva |
|---|---|
| `themes/default/index.jsx` | Ensamblaje real del escritorio Flow |
| `components/MenuBar.jsx` | Barra superior y menús de aplicación/sistema |
| `components/Dock.jsx` | Dock, magnificación, arrastre, menús y auto-ocultación |
| `components/Launchpad.jsx` | Lanzador, búsqueda, categorías y arrastre al Dock |
| `components/ControlCenter.jsx` | Reproductor, volumen, brillo, Wi-Fi, Bluetooth y controles rápidos |
| `components/NotificationCenter.jsx` | Notificaciones e interfaz de calendario |
| `components/Window.jsx` | Marcos y acciones de ventana |
| `components/Menu.jsx` | Menús, submenús y navegación por teclado |
| `apps/files/` | Gestor de archivos con pestañas, vistas y Quick Look |

La verificación `scripts/verify-flow-interface-parity.sh` comprueba el pin, la existencia de estos componentes, las funciones esenciales y que la entrada de Flow y sus tokens originales no hayan sido sustituidos.

## Capa NOVAOS: responsabilidad de sistema

La UI no debe simular los controles. Cada control debe actuar sobre hardware y servicios reales:

- Audio y reproducción: PipeWire/WirePlumber, dispositivos de salida, volumen y estado multimedia.
- Brillo y pantalla: backlight disponible, modos de pantalla, escalado y Night Light cuando esté soportado.
- Conectividad: NetworkManager o adaptador de red equivalente, Wi-Fi, Bluetooth y estados reales.
- Energía: batería, suspensión, ahorro de energía y perfiles térmicos cuando el hardware lo admita.
- Ventanas e input: mantener respuesta fluida, foco, latencia baja, accesibilidad y compatibilidad de aplicaciones.
- Almacenamiento: discos, USB, montaje, expulsión, papelera y recuperación segura.
- Mantenimiento: actualizaciones firmadas de NOVAOS, diagnóstico, telemetría local y registros.
- NOVAAI: integración futura opcional, aislada y sin ralentizar el escritorio básico.

Los adaptadores deben devolver estados reales, informar de funciones no disponibles y no mostrar controles activos falsos. No se debe afirmar compatibilidad de un chipset solo porque exista un paquete de firmware.

## Rendimiento: criterios medibles

La optimización no consiste en eliminar funciones visuales ni en reducir la interfaz a una maqueta. Debe medirse en la máquina real:

- tiempo desde el gestor de arranque hasta el escritorio utilizable;
- RAM en reposo tras estabilizar la sesión;
- CPU/GPU al mover ventanas, abrir el Dock y usar el centro de control;
- latencia y fluidez del puntero/teclado;
- consumo en reposo y reproducción multimedia;
- temperatura, ventiladores y suspensión/reanudación;
- comportamiento con almacenamiento HDD y SSD.

Los perfiles de bajo consumo pueden reducir blur, animaciones o efectos únicamente mediante opciones soportadas y de forma explícita; no cambian de forma arbitraria la geometría de Flow.

## Estado y limitaciones actuales

La preview actual sigue usando el servidor gráfico nativo, el SDK y el runtime incluidos en el pin upstream, junto con Debian 13 y adaptaciones de NOVAOS. Eso proporciona la base nativa para conservar Flow, pero **no equivale todavía a un motor de sistema NOVAOS reescrito ni a optimizaciones de hardware verificadas**.

La compatibilidad de GPU, Wi-Fi, audio, suspensión, teclado/touchpad y consumo debe verificarse físicamente en cada equipo objetivo. Las pruebas estáticas de ISO no sustituyen esas pruebas.

## Regla de cambios

No se debe crear otro escritorio paralelo en `desktop/nova-theme/index.jsx`, reemplazar los tokens de Flow ni sustituir las funciones descritas por una implementación visual aproximada. Toda modificación de la capa Flow requiere:

1. explicar la razón y el impacto;
2. mantener la misma funcionalidad o documentar una limitación real;
3. ejecutar QA de paridad;
4. comparar capturas en la misma resolución y escala;
5. comprobar uso de recursos y regresiones de interacción.
