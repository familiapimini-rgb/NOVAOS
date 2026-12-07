# NOVAOS 2.0 Lite — objetivo ASUS X1502VA

NOVAOS 2.0 Lite se basa en Debian 13 Trixie amd64 y una sesión Wayland reducida: labwc, una instancia de Waybar para barra superior y Dock, Wofi y PCManFM. No instala GNOME, KDE, XFCE, Openbox, Plank ni compositor de efectos separado. El escritorio no ejecuta animaciones continuas ni fondos animados y no sondea sensores cada segundo.

## Eficiencia y consumo

La imagen está diseñada para poco consumo, pero no se publicará una cifra de RAM ni watts como real sin arrancar y medir el VivoBook físico. ZRAM usa zstd y hasta 25 % de RAM. La caché del kernel no se purga en segundo plano. El actualizador semanal se ejecuta como una unidad oneshot con prioridad CPU/IO baja; no mantiene un daemon residente.

## NOVA Hardware Center

- Inventario PCI/USB mediante Vendor ID, Device ID y modalias.
- Driver activo, versión que declare modinfo y versión del kernel cargado.
- Paquete Debian propietario del módulo cuando puede identificarse.
- Versión instalada frente a candidato firmado de APT para kernel, firmware, microcódigo y Mesa.
- Actualización automática semanal desde Debian y Debian Backports firmados.
- BIOS/UEFI mediante fwupd/LVFS si existe cápsula firmada compatible.
- Comparador BIOS exclusivo ASUS X1502VA.

La mayoría de drivers Linux está integrada en el kernel, no publicada como un instalador OEM independiente. Por eso NOVA informa tanto la versión del módulo como el paquete que lo actualiza. No descarga drivers desde webs genéricas ni ejecuta .exe/.run.

## BIOS ASUS X1502VA

El comprobador valida fabricante/modelo DMI, lee la BIOS actual y consulta la página ASUS del X1502VA. Descarga solo si detecta una versión más nueva y obtiene a la vez una URL del dominio ASUS y un SHA-256 oficial coincidente. Si ASUS no publica esos datos de forma parseable, bloquea la descarga automática y muestra el soporte oficial. El programa nunca ejecuta ni flashea una BIOS.

Comandos: novaos-asus-bios check, novaos-asus-bios download y novaos-asus-bios guide.

## Secure Boot y juegos

Se conserva el arranque firmado y la validación EAC existente. Las pruebas estáticas no demuestran compatibilidad real con Fortnite o Warframe. Requiere prueba en el X1502VA: arranque, MT7902 Wi-Fi, audio, brillo, batería, suspensión, rendimiento, temperatura y juegos.

## Validación física pendiente

La CI puede comprobar los scripts, dependencias y estructura ISO. Solo el equipo real permite validar consumo en reposo, ventiladores/EC, suspensión, Wi-Fi, sonido y juegos. La publicación no debe describir esas pruebas como aprobadas hasta realizarlas.
