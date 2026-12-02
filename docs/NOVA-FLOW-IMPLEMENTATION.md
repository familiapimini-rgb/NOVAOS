# NOVAOS Flow — integración técnica

## Decisión de arquitectura

NOVAOS usa el código fuente abierto de LordOS como base de su escritorio nativo, no una reimplementación visual en XFCE/X11. El submódulo está fijado a un commit revisado:

- Repositorio upstream: https://github.com/lordbasex/LordOS
- Commit: fdf0818c2bcafbe84e38b420507d60ce3326d619
- Licencia del código propio upstream: MIT
- Base de distribución: Debian 13 Trixie amd64

El servidor nativo aporta la composición Wayland, las superficies, gestión de foco, ventanas, entrada y procesos de sesión. El motor de interfaz usa QuickJS y React. NOVA integra el tema Flow original y adapta sus recursos y metadatos a NOVA Flow.

## Qué se conserva e integra del código Flow

La compilación procesa los módulos originales de themes/default, incluidos:

- Dock.jsx: activación, magnificación, gestos, reordenamiento y auto-ocultación.
- MenuBar.jsx: barra superior y menú de la aplicación.
- Launchpad.jsx: lanzador y búsqueda de aplicaciones.
- ControlCenter.jsx: panel de controles rápidos.
- NotificationCenter.jsx: notificaciones.
- Window.jsx: marcos e interacción de ventanas.
- Menu.jsx: menús contextuales y de aplicación.

El runtime integra también las aplicaciones nativas y las páginas de Settings. El proceso scripts/build-nova-theme.sh comprueba la presencia de los componentes y compila los bundles default, greeter, app-host, theme-host y sysapps.

## Adaptaciones NOVA

scripts/prepare-novaos-flow.py hace modificaciones controladas sobre el árbol fijado:

1. Cambia la identidad visible del menú superior a NOVAOS y utiliza un glifo NOVA original.
2. Conserva la lógica real del Dock y reemplaza el icono de papelera por un dibujo NOVA.
3. Configura los accesos rápidos de apariencia del Centro de control con la paleta NOVA.
4. Adapta la pantalla de acceso como NOVA Access, conservando el protocolo y el funcionamiento de sesión.
5. Adapta About y las cadenas visibles de identidad.
6. Sustituye arte de marca upstream en los recursos de arranque, GRUB y Plymouth por el símbolo NOVA.
7. Genera identidad de versión y hostname NOVAOS para el sistema Live.
8. Evita instalar la colección de fondos de marca upstream como si fuera material NOVA.

La transformación no reemplaza indiscriminadamente todos los identificadores internos. Se conservan algunas rutas y nombres de servicio upstream en esta primera integración para evitar romper compatibilidad. Deben renombrarse de forma deliberada y con pruebas antes de retirarlos.

## Construcción y verificación

scripts/build-novaos-native.sh comprueba arquitectura y pin upstream, ejecuta la adaptación NOVA, compila el escritorio y el servidor, empaqueta dependencias y construye la ISO Live e instalable con BIOS/UEFI.

scripts/test-novaos-native-iso.sh inspecciona el archivo ISO real: estructura ISO9660, entradas BIOS y UEFI, SquashFS, compositor/servidor nativo, sesión, bundles Flow, NOVA Access, identidad os-release y ausencia del shell X11 anterior.

La aprobación de esta prueba es QA estática del medio. No equivale a una prueba física del HP All-in-One ni de otros equipos.

## Licencias y marcas

El código propio upstream está licenciado bajo MIT. Las copias o porciones sustanciales conservan el aviso de copyright y el texto de licencia del proyecto. El archivo upstream THIRD_PARTY.md enumera QuickJS, stb, Monocypher, protocolos Wayland, fuentes, datos y otros elementos con licencias distintas.

No se redistribuyen las marcas, logotipos, mascota, fondos promocionales ni capturas de LordOS como recursos NOVA. NOVAOS mantiene su identidad. El reconocimiento de procedencia del motor se conserva en este documento y en los avisos de licencia incluidos en el árbol upstream.


## Separación de actualizaciones

La adaptación de empaquetado elimina la instalación de `packaging/apt/lordos.sources`, su clave de firma y el bloque de `postinst` que habilita el repositorio `lordos.org`. También elimina la entrada de `postrm` que retiraba esa fuente al desinstalar el paquete, porque NOVAOS no la instala. En la preview, el sistema conserva los repositorios Debian configurados en la imagen. NOVAOS no se conectará al repositorio de actualizaciones de LordOS; un repositorio de NOVA requiere publicación firmada propia y migraciones verificadas.

La inspección estática de la ISO falla si aparecen el archivo fuente APT de LordOS, su clave de repositorio o la colección de fondos de marca upstream.
