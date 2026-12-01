# Arquitectura NOVAOS

Pila base: Debian 13, Xorg, Openbox, Picom, Tint2, Plank, jgmenu, PCManFM y NetSurf.

- Xorg maximiza compatibilidad con equipos y controladores antiguos.
- Openbox gestiona ventanas con bajo consumo y un tema NOVA-MacGlass propio: controles de cierre/minimizar/maximizar a la izquierda, rojo/amarillo/verde y título centrado.
- Arc-Dark aporta una capa GTK uniforme y ligera sin instalar un entorno de escritorio completo.
- Picom compone transparencias, sombras y blur.
- Tint2 crea la barra superior glass, delgada y a todo lo ancho, con lanzador NOVA, ventanas, bandeja, batería, estado y reloj.
- Plank crea el dock inferior glass, centrado, largo y de perfil bajo. El tema reduce la opacidad para que Picom difumine el wallpaper detrás; zoom al 135 %, tamaños adaptables y modo auto-hide del dock.
- jgmenu abre el menú junto al puntero del botón NOVA; no se posiciona en el centro de la pantalla.
- NetworkManager y nm-applet gestionan Wi-Fi y conexiones; Blueman gestiona Bluetooth.
- PipeWire/WirePlumber se inician en la sesión de usuario y entregan audio a wpctl/Pavucontrol.
- YAD ofrece controles gráficos de volumen y brillo; brightnessctl actúa cuando el hardware publica una interfaz de retroiluminación.
- HardInfo2 proporciona el inventario visual; NOVA Drivers añade diagnóstico PCI/USB, módulos activos, errores de firmware y recomendación NVIDIA sin instalar paquetes a ciegas.
- Debian aporta firmware para familias Intel, AMD, NVIDIA, Broadcom, Realtek, Atheros, MediaTek, Qualcomm y otros fabricantes, además de drivers Xorg AMDGPU/Radeon/Intel/Nouveau. El soporte definitivo depende de IDs de dispositivo y pruebas reales.
- LightDM + Slick Greeter presentan la pantalla de bienvenida; Light-Locker delega el bloqueo protegido a LightDM.
- PCManFM forma la base de Finder.
- NetSurf es el navegador inicial ligero.
- GPS solo muestra datos cuando hay un receptor compatible y gpsd configurado.

Los perfiles no eliminan el aspecto glass. Ajustan blur/sombras para que hardware limitado conserve respuesta. La translucidez, el menú, la barra, el dock y el zoom permanecen.

La disponibilidad de controles se detecta por dispositivo. La presencia de un control no implica que todos los portátiles soporten brillo por software, GPS integrado, Wi-Fi o Bluetooth habilitados.
