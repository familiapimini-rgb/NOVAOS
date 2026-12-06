# NOVA Hardware Center

NOVAOS incluye un panel propio para inventariar componentes, identificar controladores activos y actualizar el kernel firmado, firmware, microcódigo Intel y Mesa desde los repositorios oficiales de Debian.

## Qué detecta

El panel combina los identificadores PCI/USB con los módulos enlazados, interfaces inalámbricas, versión del kernel, sensores térmicos, información DMI de BIOS/UEFI, estado Secure Boot y TPM. No intenta instalar un módulo por el nombre comercial del portátil: primero lee el identificador real del dispositivo.

## Kernel y controladores

El instalador configura Debian Trixie y Trixie Backports. El kernel x86-64 se instala explícitamente desde Trixie Backports mediante el metapaquete linux-image-amd64, cuyo paquete procede de linux-signed-amd64 de Debian. Las actualizaciones posteriores usan el mismo canal. El comprobador de la ISO verifica la firma del kernel que se empaqueta.

El firmware se actualiza con paquetes Debian como firmware-iwlwifi, firmware-realtek, firmware-mediatek, firmware-intel-graphics, firmware-sof-signed, firmware-misc-nonfree y los demás controladores de firmware incluidos. Intel microcode se actualiza mediante intel-microcode. El panel no descarga scripts de drivers aleatorios ni intenta firmar módulos externos con claves propias.

Para EAC Linux v2, los módulos cargados deben cumplir la política de confianza de Epic. Por eso NOVA prioriza drivers integrados en el kernel y distribuidos/firmados por Debian. Un módulo Wi-Fi externo sin firmar no debe cargarse en el perfil de juego con Secure Boot/EAC.

## Límites de CPU

El panel puede escribir PL1/PL2 a través de Intel RAPL cuando el kernel expone esos límites como interfaces sysfs escribibles. Permite aplicar el perfil a la sesión actual o guardarlo para volver a aplicarlo en el arranque. El perfil inicial sugerido para un Intel Core i5-13420H es 18 W PL1 y 30 W PL2, editable por el usuario.

No modifica voltajes, MSR arbitrarios, PROCHOT ni las protecciones térmicas del procesador. El límite PL1/PL2 no fija una temperatura exacta: solo reduce la potencia disponible; la temperatura varía con la carga y el entorno. En equipos que no expongan Intel RAPL, estos controles se muestran como no disponibles.

## RAM y caché

Linux no tiene la Standby List de Windows con la misma semántica. El kernel recupera páginas de caché automáticamente según la presión de memoria. NOVA habilita ZRAM con zstd y tamaño máximo del 25 % de la RAM. El botón manual usa drop_caches tras sync y queda reservado para diagnóstico: no se ejecuta en segundo plano, porque purgar caché recurrentemente puede ralentizar juegos y aplicaciones.

## Ventiladores

NOVA reutiliza el detector/servicio de refrigeración integrado en el escritorio: lord-fand. Solo toma control de PWM cuando encuentra un controlador compatible explícitamente admitido. En portátiles, el controlador embebido (EC) suele gestionar los ventiladores; en ese caso NOVA muestra temperatura/RPM como solo lectura. No se intenta escribir directamente en el EC de un VivoBook sin un perfil de hardware probado.

## BIOS y UEFI

fwupd consulta dispositivos y versiones de firmware publicados por LVFS. La actualización de BIOS solo se inicia por una acción explícita del usuario. No todos los modelos ASUS publican BIOS en LVFS; la ausencia de una actualización en fwupd no implica que el BIOS esté actualizado. Mantén el cargador conectado y sigue los avisos del fabricante.

## Pruebas pendientes en hardware

La CI puede verificar que el applet y las herramientas están dentro de la ISO, que el kernel está firmado y que los scripts pasan validación. Solo el arranque en el ASUS VivoBook 15 X1502VA puede confirmar el identificador WLAN concreto, el firmware exacto, VT-d/TPM disponibles, la lectura de sensores, el acceso Intel RAPL, los RPM y si el EC expone algún control manual. Fortnite y Warframe requieren sus propias pruebas reales después de instalar.
