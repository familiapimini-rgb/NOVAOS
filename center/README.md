# NOVAOS — centro de actualizaciones

Escritorio NOVA, sencillo. La interfaz toma la base visual de un escritorio
tipo LordOS / macOS: barra arriba, Dock abajo, ventana con semáforos. No es
LordOS, no usa su código y no instala Cutefish ni macOS.

Dentro va el **centro de actualizaciones** de BIOS y controladores. El primer
equipo de la ficha es el **ASUS Vivobook 15 X1502VA** (Core i5 de 13.ª).

## Qué hace el centro

1. Lee fabricante, modelo, procesador, RAM, BIOS, EC y los dispositivos PCI.
2. Compara el número de BIOS con la última versión oficial confirmada.
3. Los controladores de Linux son el kernel y `linux-firmware`. Los paquetes
   de la web de ASUS son de Windows: se muestran, no se ejecutan.
4. La BIOS no se flashea sola. ASUS no tiene instalador Linux en este modelo.
   El centro comprueba el ZIP y prepara una USB FAT32 de al menos 1 GB.
   El flasheo es EZ Flash. Los pasos están en [docs/EZ-FLASH.md](docs/EZ-FLASH.md).

## Ficha del X1502VA

Consultada el 2026-12-06. Ese día la última BIOS para EZ Flash era la **306**
(2025-06-27, 13.38 MB):

```
9955628a653e05a52349c62dd4f9de48f926aa037755daf94bcb736e9bc7ebd0
```

Si ASUS publica una más nueva, no uses ese SHA.

https://www.asus.com/laptops/for-home/vivobook/vivobook-15-x1502/helpdesk_bios?model2Name=X1502VA

## En el portátil

```sh
nova-center scan
nova-center compare
nova-center fetch
nova-center verify ~/Descargas/BIOS-EZ.zip
CONFIRM=drivers sudo nova-center update-drivers
sudo CONFIRM_DEVICE=/dev/sdX nova-center usb-prepare /dev/sdX ~/Descargas/BIOS-EZ.zip
```

`usb-prepare` formatea el disco. Tiene que ser extraíble, de 1 GB o más, y
`CONFIRM_DEVICE` debe repetir la misma ruta.

```sh
sh bin/nova-center selftest
```

El repositorio del sistema, aparte de este centro, sigue en
[NOVAOS](https://github.com/familiapimini-rgb/NOVAOS).
