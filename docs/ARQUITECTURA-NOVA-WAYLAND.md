# NOVAOS — arquitectura nativa Wayland

> **Estado:** migración arquitectónica iniciada; todavía no es una ISO ni un escritorio compilado.
> El escritorio X11/Openbox/Plank/Picom de NOVAOS 1.0.0 pasa a ser el prototipo anterior, no la
> arquitectura objetivo.

## Decisión

NOVAOS adoptará una arquitectura de escritorio nativa basada en el motor abierto de LordOS,
adaptada y mantenida como un fork de NOVA. No instalaremos LordOS y no cambiaremos únicamente su
nombre, el fondo o el logotipo. NOVAOS tendrá su propio tema de escritorio, pantalla de acceso,
marca, recursos, valores visuales, configuración, nombres visibles, paquetes y pruebas.

El código de motor se usa como base técnica porque ya implementa lo que el prototipo X11 intentaba
simular con varias aplicaciones independientes: composición de ventanas, escritorio, barra,
Dock, menús, capas, gestos, aplicaciones Linux y aplicaciones nativas con un mismo gestor de
ventanas. El tema NOVA se construirá aparte del tema Flow y será el escritorio predeterminado.

## Fuente upstream fijada

| Campo | Valor |
|---|---|
| Repositorio | https://github.com/lordbasex/LordOS |
| Commit fijado | `fdf0818c2bcafbe84e38b420507d60ce3326d619` |
| Versión descrita por upstream | 0.8.9.6.3-beta |
| Fecha de esa versión | 30 de noviembre de 2026 |
| Licencia del código propio upstream | MIT |
| Ruta del submódulo en NOVAOS | `vendor/upstream/lordos` |

El submódulo fija un commit, no una rama flotante. Actualizarlo requiere revisar el cambio,
actualizar el pin, comprobar licencias y volver a ejecutar las pruebas.

## Qué hace cada capa y qué reutilizará NOVAOS

| Capa upstream | Función técnica | Tratamiento NOVAOS |
|---|---|---|
| `server/src/kms.c`, `input.c`, `canvas.c` | DRM/KMS, entrada evdev y rasterizado 2D | Adoptar como base del servidor gráfico; conservar sus avisos MIT |
| `server/src/wl/` | Compositor Wayland, superficies, protocolos, ventanas y Xwayland | Adoptar y reidentificar como servicio NOVA |
| `server/src/ui/` | Árbol de nodos nativos, estilos, layout flexbox, texto, pintura, QuickJS | Adoptar como motor de UI |
| `runtime/` | Integración React/reconciler con nodos del motor | Adoptar como runtime de temas y aplicaciones |
| `sdk/` | Gestor de ventanas, eventos, capas, menús, controles, notificaciones, ajustes y APIs del sistema | Adoptar como API interna NOVA tras la adaptación de nombres y rutas |
| `apps/` | Aplicaciones de escritorio separadas del tema | Evaluar y adaptar las aplicaciones necesarias; Archivos será la primera integración de referencia |
| `themes/default/` | Flow: implementación concreta de un escritorio | **No será el tema final ni se copiará como tema predeterminado** |
| `themes/greeter/` | Interfaz de acceso/bloqueo | Reimplementar la experiencia visual NOVA usando el mecanismo de sesión |
| `tools/iso/` | Empaquetado Debian, instalador, SquashFS, GRUB e ISO | Adaptar para crear paquetes y una ISO NOVA, sin publicar binarios con nombres o marca LordOS |

### Por qué no se continúa con Openbox + Plank + Tint2 + Picom

Esa combinación reparte el escritorio entre procesos distintos: un gestor de ventanas,
un dock, una barra, un menú y un compositor. Las superposiciones y el orden de entrada se vuelven
frágiles cuando el Dock tapa un menú, una ventana cubre el panel o se abre una notificación.

En el motor Wayland la posición y el dibujo de las ventanas, el foco, las superficies y las capas
pertenecen a un único servidor. React describe la interfaz; el código nativo compone y desplaza
las ventanas. El movimiento de una ventana no debe volver a renderizar toda la barra, el Dock y
todas las ventanas con cada evento del mouse.

## Identidad y separación de NOVA

La distribución instalada se presentará como NOVAOS. Los nombres visibles y los identificadores
del sistema se migrarán de forma controlada:

- Servicio de sesión: `nova-sessiond`.
- Servidor gráfico: `nova-server`.
- Paquetes: `novaos-desktop`, `novaos-live` y paquetes NOVA separados por función.
- Datos, configuración y cachés: rutas `/usr/lib/novaos`, `/etc/novaos`,
  `/var/lib/novaos` y `~/.config/novaos`.
- Interfaces D-Bus: nombres de dominio `org.novaos.*`.
- Entradas de GRUB, Plymouth, display manager, hostname Live, instalador, About y documentación:
  únicamente NOVAOS.

La transformación no será un reemplazo global ciego de texto. Cada unidad, ruta, nombre de
binario, identificador D-Bus, permiso, archivo de configuración y herramienta de diagnóstico se
migrará y se probará explícitamente. Los identificadores internos que convenga conservar por
compatibilidad quedarán dentro del árbol de origen, nunca como identidad del producto instalado.

## Escritorio NOVA: componentes que se construirán

El tema NOVA será una implementación nueva sobre el SDK, dentro de una carpeta propia
(`desktop/nova-theme` durante el desarrollo). No importará los componentes visuales de Flow.

1. **NOVA Menu Bar:** barra superior baja, transparente y contextual; menú NOVA a la izquierda,
   menú de la aplicación activa y estado/reloj a la derecha.
2. **NOVA Dock:** barra inferior horizontal, larga y plana; flotante, glass, ampliación al pasar
   el puntero, indicadores de aplicaciones activas, reordenamiento y auto-ocultación.
3. **NOVA Launcher:** vista de aplicaciones a pantalla completa, búsqueda instantánea y categorías.
4. **NOVA Control Center:** conectividad, audio, brillo, modo visual, energía, notificaciones y
   controles de pantalla en un panel único.
5. **NOVA Notification Center:** notificaciones agrupadas, modo No molestar y calendario.
6. **NOVA Windows:** marcos, controles propios, esquinas y sombras coherentes, menús de ventana,
   ajuste a bordes y animaciones de minimizar/restaurar.
7. **NOVA Finder:** gestor integrado en el escritorio, con pestañas, columnas, galería, búsqueda,
   vista previa, operaciones de archivos y volúmenes.
8. **NOVA Login / Lock:** pantalla independiente de acceso y bloqueo, reloj, usuario, contraseña y
   energía; fondo y marca propios.
9. **NOVA Boot:** menú de arranque y Plymouth propios, con símbolo NOVA original y barra de progreso.
10. **NOVA Settings:** panel de sistema coherente con el mismo lenguaje visual.

## Compilación y validación objetivo

El árbol upstream documenta esta secuencia de desarrollo:

1. Compilar el servidor nativo desde `server/` en Debian 13 Trixie.
2. Instalar dependencias de desarrollo comprobadas para Wayland, audio, vídeo, GPU y funciones
   habilitadas; no instalar paquetes de desarrollo indiscriminadamente en la ISO final.
3. Compilar los temas y aplicaciones React con el proceso del runtime.
4. Empaquetar motor, tema NOVA, aplicaciones, greeter, recursos, firmware y utilidades en paquetes
   NOVA con licencias y manifiestos.
5. Construir la ISO Live e instalable amd64 BIOS/UEFI.
6. Ejecutar pruebas estáticas y de sesión en VM; después, pruebas físicas en el HP All-in-One y
   ASUS antes de afirmar compatibilidad.

La lista de firmware de referencia incluye las familias Intel, Realtek, Atheros, Broadcom y
MediaTek, además de firmware de audio SOF. La presencia de un paquete no garantiza que un chipset
sea compatible: hay que comprobar el ID PCI/USB, el módulo enlazado y los errores de firmware.

## Criterios de aceptación

- El escritorio instalado no arranca Openbox, Plank, Tint2 ni Picom como shell principal.
- Un único servidor administra foco, ventanas, capas, menús, puntero y composición.
- El Dock permanece por encima o por debajo de las ventanas según su capa; los clics respetan
  el mismo orden visual.
- Las aplicaciones GTK/Qt/Wayland aparecen como ventanas normales; las aplicaciones solo X11
  se abren a través de Xwayland cuando esté habilitado.
- Barra, Dock, menús, control center, launcher, ventanas y greeter usan componentes y recursos NOVA.
- No se redistribuyen el nombre, corona, mascota, fondos, iconos ni capturas de marca LordOS.
- Las licencias, avisos de copyright y componentes de terceros se conservan.
- La ISO no se publica hasta superar la validación y un arranque de sesión comprobable.

## Límite actual

El pin del código fuente y esta arquitectura no significan que NOVAOS ya tenga el nuevo escritorio.
La ISO 1.0.0 anterior sigue siendo la compilación X11. Esta rama inicia la migración; aún faltan
la adaptación de nombres del motor, el tema NOVA, el greeter NOVA, el paquete NOVA y la nueva ISO.
