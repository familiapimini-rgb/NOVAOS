# NOVAOS — licencias, procedencia y marca

## Código de motor

El árbol fijado en `vendor/upstream/lordos` es una dependencia upstream de LordOS, no código
escrito originalmente por NOVAOS. El archivo `LICENSE` upstream publica su código propio bajo
MIT y atribuye el copyright a iPERFEX y a los colaboradores de LordOS (2026).

Al incorporar o modificar partes de ese código, NOVAOS debe conservar el aviso de copyright y el
texto de licencia MIT en todas las copias sustanciales. El About de NOVAOS y la documentación de
código fuente reconocerán la procedencia del motor; no se presentará ese código como creado desde
cero por NOVA.

## Componentes de terceros

El inventario upstream `THIRD_PARTY.md` distingue QuickJS, stb, Monocypher, protocolos Wayland,
fuentes, bibliotecas y otros componentes. Cada componente conserva su propia licencia. El motor
también enlaza paquetes Debian con licencias distintas (incluyendo LGPL, GPL, BSD, MIT y Apache).

La ISO de NOVA debe llevar:
- licencias y avisos de los paquetes instalados;
- avisos de cada componente vendorizado;
- texto MIT upstream sin cambios;
- un SBOM o lista de paquetes con origen y versión;
- código fuente de los componentes redistribuidos cuando lo requiera su licencia.

No se tratará todo el contenido de la distribución como MIT por el mero hecho de que el motor
upstream lo sea.

## Marca y recursos

NOVAOS tendrá identidad propia. No se copiarán ni redistribuirán el nombre LordOS, su corona,
Lumo, sus fondos de marca, iconos, fuentes de marca, capturas promocionales ni los logotipos del
proyecto. Tampoco se usará Flow como tema final con un cambio de nombre. El tema NOVA y sus
recursos se desarrollarán de forma independiente.

La política upstream separa explícitamente la licencia MIT de su nombre, logotipo y mascota. Por
eso el fork conservará los avisos del código sin adoptar sus marcas.

## Transparencia de procedencia

En About y en el inventario técnico podrá aparecer un aviso del tipo:

> NOVAOS incorpora y modifica componentes de escritorio cuyo código base se publicó bajo MIT
> por iPERFEX y colaboradores de LordOS. NOVAOS mantiene su propia identidad, integración,
> tema, aplicaciones seleccionadas y distribución.

El texto final de About se revisará junto con la lista real de componentes incluidos; no se
afirmará que NOVAOS escribió componentes que solo adaptó.
