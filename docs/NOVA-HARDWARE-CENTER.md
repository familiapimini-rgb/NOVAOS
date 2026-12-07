# NOVA Hardware Center

NOVAOS incluye un panel propio para inventariar componentes, identificar controladores activos y actualizar el kernel firmado, firmware, microcódigo Intel y Mesa desde los repositorios oficiales de Debian.

## Qué detecta

El panel combina los identificadores PCI/USB con los módulos enlazados, interfaces inalámbricas, versión del kernel, sensores térmicos, información DMI de BIOS/UEFI, estado Secure Boot y TPM. No intenta instalar un módulo por el nombre comercial del portátil: primero lee el identificador real del dispositivo.

## Kernel y controladores

El instalador configura Debian Trixie y Trixie Backports. El kernel x86-64 se instala explícitamente desde Trixie Backports mediante el metapaquete linux-image-amd64, cuyo paquete procede de linux-signed-amd64 de Debian. Las actualizaciones posteriores usan el mismo canal. El comprobador de la ISO verifica la firma del kernel que se empaqueta.

El gestor NOVA lee cada ID PCI/USB, el modalias, el módulo enlazado, los módulos candidatos del kernel y las dependencias de firmware que declara modinfo. A partir de esos datos selecciona los paquetes necesarios: firmware-iwlwifi, firmware-realtek, firmware-mediatek, firmware-intel-graphics, firmware-amd-graphics, firmware-sof-signed, paquetes específicos de Bluetooth/Qualcomm cuando corresponda, Mesa/Vulkan para GPU y microcódigo según el fabricante de CPU. Si un módulo menos común solicita un blob ausente, comprueba también el paquete genérico firmware-misc-nonfree.

Solo instala paquetes que tengan candidato en los repositorios configurados y que APT pueda verificar mediante firmas. No descarga drivers .exe, .run, ZIP ni módulos DKMS de terceros de forma automática. Los dispositivos no reconocidos se reportan con IDs y módulos candidatos para investigación en fuentes del kernel, Debian y páginas OEM oficiales.

Para EAC Linux v2, los módulos cargados deben cumplir la política de confianza de Epic. Por eso NOVA prioriza drivers integrados en el kernel y distribuidos/firmados por Debian. Un módulo Wi-Fi externo sin firmar no debe cargarse en el perfil de juego con Secure Boot/EAC.

## Límites de CPU

El panel puede escribir PL1/PL2 a través de Intel RAPL cuando el kernel expone esos límites como interfaces sysfs escribibles. Permite aplicar el perfil a la sesión actual o guardarlo para volver a aplicarlo en el arranque. El perfil inicial sugerido para un Intel Core i5-13420H es 18 W PL1 y 30 W PL2, editable por el usuario.

No modifica voltajes, MSR arbitrarios, PROCHOT ni las protecciones térmicas del procesador. El límite PL1/PL2 no fija una temperatura exacta: solo reduce la potencia disponible; la temperatura varía con la carga y el entorno. En equipos que no expongan Intel RAPL, estos controles se muestran como no disponibles.

## RAM y caché

Linux no tiene la Standby List de Windows con la misma semántica. El kernel recupera páginas de caché automáticamente según la presión de memoria. NOVA habilita ZRAM con zstd y tamaño máximo del 25 % de la RAM. El botón manual usa drop_caches tras sync y queda reservado para diagnóstico: no se ejecuta en segundo plano, porque purgar caché recurrentemente puede ralentizar juegos y aplicaciones.

## Ventiladores

NOVA reutiliza el detector/servicio de refrigeración integrado en el escritorio: lord-fand. Solo toma control de PWM cuando encuentra un controlador compatible explícitamente admitido. En portátiles, el controlador embebido (EC) suele gestionar los ventiladores; en ese caso NOVA muestra temperatura/RPM como solo lectura. No se intenta escribir directamente en el EC de un VivoBook sin un perfil de hardware probado.

## BIOS y UEFI

El gestor sincroniza metadatos LVFS y muestra dispositivos, remotos y versiones compatibles mediante fwupd. Las cápsulas LVFS se validan criptográficamente y deben coincidir con el GUID/CHID del equipo. La actualización de BIOS/UEFI nunca se incluye en la actualización rutinaria de drivers: requiere pulsar la acción de instalación, revisar la oferta fwupd y seguir sus avisos de energía/reinicio. Si el OEM no publica el modelo en LVFS, NOVA muestra el portal oficial de ASUS/HP/Lenovo/Dell/Acer y no fuerza una BIOS de otro SKU ni instala paquetes descargados de páginas no verificadas.

## Pruebas pendientes en hardware

La CI puede verificar que el applet y las herramientas están dentro de la ISO, que el kernel está firmado y que los scripts pasan validación. Solo el arranque en el ASUS VivoBook 15 X1502VA puede confirmar el identificador WLAN concreto, el firmware exacto, VT-d/TPM disponibles, la lectura de sensores, el acceso Intel RAPL, los RPM y si el EC expone algún control manual. Fortnite y Warframe requieren sus propias pruebas reales después de instalar.


## Identificación cuando el fabricante no ofrece un driver Linux

El diagnóstico muestra los IDs numéricos del dispositivo y los módulos candidatos que resuelve `modprobe --resolve-alias`. Para dispositivos enlazados, muestra el módulo activo, el archivo de módulo, el paquete Debian propietario y los ficheros de firmware que `modinfo` declara y que no aparecen instalados. También consulta el registro del kernel para detectar errores de carga de firmware. Esto distingue entre (a) módulo existente pero blob de firmware ausente, (b) módulo conocido no enlazado, y (c) dispositivo sin soporte en el kernel instalado.

Los IDs no se resuelven buscando un "driver de motherboard" genérico: la placa integra distintos chips. Cuando no hay controlador upstream, el panel informa de la falta de soporte y conserva el ID exacto para buscar notas del fabricante y del kernel. Un controlador externo solo podría añadirse en una revisión separada si el código, procedencia, licencia, arquitectura y política de firma Secure Boot se pueden auditar.

Fuentes integradas: [Debian Packages](https://packages.debian.org/), [Linux Kernel](https://www.kernel.org/), [linux-firmware](https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/), [LVFS](https://fwupd.org/lvfs/devicelist) y portales OEM oficiales. 
