# Arquitectura NOVAOS

Pila base: Debian 13, Xorg, Openbox, Picom, Tint2, Plank, jgmenu, PCManFM y NetSurf.

- Xorg maximiza compatibilidad con equipos y controladores antiguos.
- Openbox gestiona ventanas con bajo consumo.
- Picom compone transparencias, sombras y blur.
- Tint2 crea la barra superior con lanzador, ventanas, bandeja, batería, estado y reloj.
- Plank crea el dock inferior centrado, con zoom y ocultación inteligente.
- jgmenu es el menú principal y de energía con el tema glass.
- PCManFM forma la base del Finder.
- NetSurf es el navegador inicial ligero.
- PipeWire/WirePlumber, NetworkManager, UPower y Blueman dan integración de hardware.

Los perfiles no eliminan el aspecto glass. Ajustan blur/sombras para que hardware limitado conserve respuesta. La translucidez, el menú, la barra, el dock y el zoom permanecen.

La ubicación GPS depende de un receptor compatible y gpsd configurado. No se inventa una ubicación si el equipo no tiene GPS.
