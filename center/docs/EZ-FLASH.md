# BIOS del X1502VA con EZ Flash

ASUS no publica un instalador de BIOS para Linux en el Vivobook 15 X1502VA.
Nova Center **no escribe el chip**. Descarga el paquete oficial, comprueba el
SHA-256 y deja la memoria lista. El flasheo lo hace la propia BIOS, con
ASUS Firmware Update / EZ Flash 3, como indica la guía oficial
[FAQ 1008859](https://www.asus.com/support/faq/1008859/) (actualizada el
2026-04-22).

La ficha local se consultó el **2026-12-06**. Ese día la última
«BIOS for ASUS EZ Flash Utility» publicada para el X1502VA era:

| | |
| --- | --- |
| Versión | **306** |
| Fecha | 2025-06-27 |
| Tamaño | 13.38 MB |
| SHA-256 | `9955628a653e05a52349c62dd4f9de48f926aa037755daf94bcb736e9bc7ebd0` |

Hay otro archivo, «BIOS Update for Windows», también versión 306, de 15.89 MB,
con otro SHA (`2f8029f5…`). Ese **no** sirve para EZ Flash. Si la página de
ASUS muestra un número mayor que 306, esta ficha quedó vieja: no uses este SHA.

Página del modelo:
[BIOS del X1502VA](https://www.asus.com/laptops/for-home/vivobook/vivobook-15-x1502/helpdesk_bios?model2Name=X1502VA)

## Antes de tocar nada

- Cargador conectado durante todo el proceso.
- Batería al **20 % o más**.
- No se puede bajar de versión.
- Si el disco también arranca Windows con cifrado (BitLocker o cifrado del
  dispositivo), guarda la clave de recuperación. ASUS avisa que Windows puede
  pedirla después de cambiar la BIOS. En un disco solo Linux no aplica.
- Copia lo que tengas en la USB. Se formatea.
- No apagues, no quites la USB y no cierres la tapa mientras la barra avanza.
  Si se corta a medias, el equipo puede no volver a encender.

## La memoria USB

1. USB de **al menos 1 GB**. El archivo pesa unos 13 MB; el mínimo de 1 GB
   evita memorias raras y es el límite que acepta `usb-prepare`.
2. Formato **FAT32**. La BIOS no ve exFAT ni NTFS.
3. Desde Windows, si todavía estás ahí: clic derecho en la unidad →
   Formatear → FAT32 → Iniciar.
4. Desde Linux, solo si el archivo ya pasó `verify`:

```sh
sudo CONFIRM_DEVICE=/dev/sdX nova-center usb-prepare /dev/sdX /ruta/X1502VA-EZ.zip
```

`CONFIRM_DEVICE` tiene que ser exactamente el mismo disco. El centro rechaza
un disco que no esté marcado como extraíble, una partición (`/dev/sdb1`) y
cualquier cosa de menos de 1 GB. Revisa el nombre con `lsblk` antes.

5. Descomprime el ZIP. No renombres el archivo de dentro. La convención de
   ASUS es `ModeloAS.versión` (su propio ejemplo es `B9450FAAS.302`). En este
   equipo se espera `X1502VAAS.306`. Si al extraer el nombre es otro, copia
   ese archivo tal cual.
6. El archivo de BIOS va en la **raíz** de la USB, no dentro de una carpeta
   y no dentro del ZIP.

## En la BIOS

1. Equipo apagado, cargador puesto, USB puesta.
2. Mantén **F2** y pulsa el botón de encendido. Suelta F2 cuando aparezca la
   utilidad.
3. **F7** para el modo avanzado.
4. Pantalla **Advanced**.
5. Abre **ASUS Firmware Update**. En algunos firmware el mismo sitio se llama
   **ASUS EZ Flash 3 Utility**.
6. Elige la USB y el archivo de BIOS.
7. **Yes**. Comprueba que el número es el que descargaste. **Yes** otra vez.
8. Espera. El equipo se reinicia solo.

En modo legacy (sin el ratón de la UEFI) el camino es Advanced →
ASUS EZ Flash 3 Utility → archivo → Yes.

## Qué lee el centro del chip

De la tabla DMI, en solo lectura:

- fabricante, versión, fecha y release de la BIOS
- placa, familia y SKU
- release del controlador embebido (EC), si el firmware lo publica

El microchip SPI (Winbond, Macronix, etc.) **no sale** en esa tabla.
Nova Center no ejecuta `flashrom` ni ninguna escritura al firmware.
