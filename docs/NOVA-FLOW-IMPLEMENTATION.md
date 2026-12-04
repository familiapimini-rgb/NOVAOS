# NOVAOS Flow — integración técnica

## Decisión de arquitectura

NOVAOS conserva el servidor Wayland, el gestor de ventanas y las APIs nativas del SDK de LordOS como base técnica. La interfaz visible del escritorio predeterminado, sin embargo, debe estar implementada y mantenida por NOVAOS. LordOS Flow es la referencia concreta de la experiencia que debe reproducirse: composición, proporciones, animaciones, menús, Dock, barra superior, Finder/Files, panel de medios, volumen y brillo.

- Repositorio upstream: https://github.com/lordbasex/LordOS
- Commit fijado: `fdf0818c2bcafbe84e38b420507d60ce3326d619`
- Base de distribución: Debian 13 Trixie amd64
- Shell NOVA: `desktop/nova-theme/index.jsx` y `desktop/nova-theme/components/`

## Qué se conserva como infraestructura

- Servidor/compositor Wayland y su gestión nativa de ventanas, superficies, foco y composición.
- SDK y APIs para ventanas, capas, menús, aplicaciones, notificaciones, PipeWire, MPRIS, backlight, Wi-Fi y Bluetooth.
- Herramientas de sesión y servicios del sistema que proporcionan capacidades reales, en vez de recrearlas en JavaScript.
- Aplicaciones nativas maduras y sus operaciones, especialmente Files, cuando su reutilización conserva la funcionalidad completa (pestañas, vistas, columnas, búsqueda, previsualización, papelera, montajes y volúmenes).

No se instala LordOS como distribución ni se habilita su repositorio de paquetes. Los identificadores internos que deban conservarse por compatibilidad no se deben confundir con la marca o el shell visible.

## Qué implementa NOVA como interfaz

El constructor copia el entry point de NOVA y los componentes de `desktop/nova-theme/` sobre el tema predeterminado antes de compilar. El bundle `themes/default/theme.bundle.js` debe salir de `desktop/nova-theme/index.jsx`, no de `themes/default/index.jsx` original de upstream.

Componentes NOVA actuales o en desarrollo:

- `ControlCenter.jsx`: controles rápidos de volumen/salida PipeWire, brillo/backlight, Wi-Fi, Bluetooth y Now Playing/MPRIS.
- `NotificationCenter.jsx`: historial de notificaciones, acciones y No molestar.
- `index.jsx`: escritorio, barra superior, menú de sistema, Launcher, Dock, menús y marcos de ventana propios.
- `tokens.js`: paleta y tokens de estilo NOVA.

El shell todavía debe completar y probar la paridad visual/funcional de submenús, gestos, indicadores y todas las preferencias del Dock, estados de la barra, ventanas con marcos propios, interacción de Files/Finder y adaptación a hardware modesto. No debe presentarse como terminado solo porque el bundle compila.

## Error de la primera preview y corrección

La primera preview de Flow compilaba los módulos visuales originales de `themes/default` y copiaba únicamente el manifiesto y los tokens de NOVA. El archivo `desktop/nova-theme/index.jsx` no era la entrada del bundle. Eso daba como resultado LordOS Flow con una capa de identidad NOVA, exactamente lo que esta reconstrucción debe evitar.

La rama `novaos-native-ui-rebuild` corrige la ruta:

1. Ejecuta las adaptaciones de sistema y de licencia necesarias sobre el submódulo fijado.
2. Sustituye `themes/default/index.jsx` por el entry point NOVA.
3. Copia `desktop/nova-theme/components/` como componentes del shell NOVA.
4. Compila el tema usando el constructor del motor/SDK.
5. Exige `NOVA_NATIVE_SHELL_1` en el bundle y en el ISO final para detectar un fallback accidental al shell anterior.

La huella prueba qué entry point se empaquetó; no sustituye las pruebas visuales ni funcionales.

## Rendimiento

- La composición, movimiento, snapping y foco permanecen en el compositor/gestor de ventanas nativo.
- Los cambios de volumen, brillo, música y red deben actualizar solo sus propios controles.
- Evitar suscripciones globales o rerender de todas las ventanas por el reloj, puntero o título de una app.
- Blur restringido a Dock, barra y paneles; nunca una franja borrosa permanente en todo el escritorio.
- Modo ligero para equipos con poca RAM o GPU modesta; conservar jerarquía visual y controles accesibles.
- Medir memoria y CPU en reposo, latencia de apertura, movimiento de ventanas y animaciones.

## Construcción y QA

`scripts/build-nova-theme.sh` comprueba la presencia del entry point NOVA, copia el tema y compila el bundle. `scripts/test-novaos-native-iso.sh` comprueba la huella `NOVA_NATIVE_SHELL_1` dentro del bundle que realmente quedó en `filesystem.squashfs`, además del medio ISO, BIOS/UEFI, SquashFS, servidor, sesión y NOVA Access.

La huella es una comprobación estática. La validación real requiere además revisar el escritorio dentro de una VM y probar físicamente GPU, red, sonido, brillo, suspensión, teclado/touchpad y consumo de memoria.

## Licencias y marcas

El código propio upstream está licenciado bajo MIT; se conservan sus avisos de copyright y la licencia. Los elementos de terceros mantienen sus licencias individuales según el archivo upstream `THIRD_PARTY.md`. Se pueden usar APIs y código permitido bajo esas licencias, pero la interfaz del shell NOVA se mantiene como código NOVA y no debe presentarse el proyecto upstream como autor de las partes escritas por NOVA.

La marca NOVA, los fondos y los recursos originales siguen siendo de NOVAOS. No se redistribuyen logotipos, mascota o arte promocional de LordOS como si fueran recursos NOVA.

## Separación de actualizaciones

La preview conserva los repositorios Debian configurados y no instala la fuente APT ni la clave de LordOS. NOVAOS requerirá un repositorio de actualizaciones firmado propio cuando exista una infraestructura de publicación y verificación independiente.