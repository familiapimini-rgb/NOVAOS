# Arquitectura NOVAOS

## Objetivo

NOVAOS conserva la interfaz nativa Flow como capa gráfica y la integra con una distribución Debian 13 Trixie y, progresivamente, con servicios de sistema propios de NOVAOS.

La arquitectura se divide en cuatro capas:

1. **Interfaz Flow:** barra superior, Dock, Launchpad, gestor de ventanas, menús, Control Center, notificaciones, calendario y Files/Finder.
2. **Integración NOVAOS:** adaptadores estables entre los componentes Flow y el estado/acciones del sistema.
3. **Servicios NOVAOS:** hardware, audio, brillo, conectividad, energía, almacenamiento, seguridad, actualizaciones, diagnóstico y optimización.
4. **Base Linux:** Debian 13, kernel, firmware y paquetes de soporte.

## Base actual de la preview

- Debian GNU/Linux 13 Trixie, amd64.
- Servidor gráfico nativo Wayland en C.
- Runtime QuickJS/React y SDK del pin upstream.
- Interfaz Flow compilada desde `vendor/upstream/lordos`.
- Aplicaciones nativas, incluida Files.
- Paquetes de firmware y controladores Debian, sin garantía automática de compatibilidad.

Fuente de referencia: https://github.com/lordbasex/LordOS, commit `fdf0818c2bcafbe84e38b420507d60ce3326d619`.

## Responsabilidad de la interfaz

La interfaz no debe sustituirse por Openbox, Plank, Tint2, Picom, una maqueta web ni un shell NOVA paralelo. Tampoco debe reemplazarse el tema Flow por una reinterpretación NOVA:

- MenuBar: menú principal, menú de aplicación, ventana, indicadores, reloj y apertura del Control Center.
- Dock: magnificación, arrastre, reordenamiento, menús y auto-ocultación.
- Launchpad: búsqueda, categorías y lanzamiento.
- ControlCenter: Now Playing, volumen, selección de salida, brillo, Wi-Fi, Bluetooth, apariencia y controles rápidos disponibles.
- NotificationCenter: notificaciones, calendario y acciones.
- Window/Menu: marcos, foco, movimiento, redimensionado y menús completos.
- Files: pestañas, cuatro vistas, Quick Look, operaciones, unidades y papelera.

El script `scripts/verify-flow-interface-parity.sh` revisa el pin y las funciones clave. Los tokens y el punto de entrada original de Flow deben permanecer intactos.

## Responsabilidad de NOVAOS

La capa NOVAOS debe conectar los controles gráficos a funciones reales:

- **Audio y multimedia:** PipeWire/WirePlumber, dispositivos, volumen y estado de reproducción.
- **Pantalla:** backlight, resolución, escalado y Night Light donde haya soporte.
- **Red:** NetworkManager o servicio equivalente, Wi-Fi, Ethernet y Bluetooth.
- **Energía:** batería, suspensión y perfiles térmicos/energéticos soportados.
- **Ventanas e input:** baja latencia, foco, compatibilidad, accesibilidad y buen rendimiento de composición.
- **Almacenamiento:** discos, USB, montaje, expulsión y papelera.
- **Mantenimiento:** actualizaciones firmadas, diagnóstico y telemetría local.
- **NOVAAI:** función futura opcional, aislada para no perjudicar el escritorio base.

Los controles deben mostrar estados reales. Una función no disponible se presenta deshabilitada o con una explicación; no se simula que el hardware ha respondido.

## Rendimiento verificable

La optimización debe medirse con sesiones reales, sin confundir el tamaño ISO con eficiencia:

- tiempo de arranque hasta escritorio utilizable;
- RAM en reposo después de estabilizar la sesión;
- CPU/GPU y fotogramas al mover ventanas, abrir Dock y Control Center;
- latencia de teclado/puntero;
- consumo en reposo y reproducción;
- temperatura, gestión de ventiladores y suspensión/reanudación;
- rendimiento en HDD y SSD.

Los efectos pueden reducirse mediante opciones soportadas para equipos limitados, manteniendo la geometría y el comportamiento de Flow. No se publicarán metas de RAM, temperatura o rendimiento como resultados medidos hasta contar con registros reproducibles.

## Estado y límites

La preview actual todavía usa el servidor, SDK y runtime nativos incluidos en el pin upstream, con adaptaciones de identidad y empaquetado NOVAOS. Por tanto, **todavía no es correcto describir esos componentes como un motor reescrito por NOVAOS**. La separación e integración de servicios y optimizaciones propias es una fase pendiente.

GPU, Wi-Fi, Bluetooth, audio, suspensión, teclado/touchpad y consumo requieren validación física en cada equipo objetivo. Una prueba estática de ISO no demuestra compatibilidad de hardware.

## Regla de cambios

No crear una segunda interfaz paralela ni sobrescribir los componentes o tokens de Flow. Cualquier cambio visual requiere una razón concreta, paridad funcional, verificación automatizada, comparación de capturas a la misma resolución/escala y pruebas de uso de recursos.
