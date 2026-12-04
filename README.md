# NOVAOS 1.1.0 — Flow Native Preview

**Sistema operativo Linux Live e instalable basado en Debian 13 Trixie.** NOVAOS integra la interfaz nativa Flow de LordOS como escritorio de referencia y prepara una capa propia de integración, servicios y optimización del sistema.

## La interfaz

La experiencia gráfica debe conservar el Flow completo, no una aproximación ni un escritorio alternativo:

- **Barra superior:** menú desplegable, aplicación activa, indicadores de sistema, reloj y acceso al panel rápido.
- **Gestor de ventanas:** marcos, enfoque, movimiento, redimensionado, minimizar, maximizar, restaurar y ajuste.
- **Dock:** magnificación, auto-ocultación, aplicaciones activas, arrastre, reordenamiento y menús contextuales.
- **Launchpad:** búsqueda, categorías y lanzamiento de aplicaciones.
- **Centro de control:** Now Playing, volumen y salidas de audio, brillo cuando el dispositivo lo soporta, Wi-Fi, Bluetooth y controles rápidos.
- **Centro de notificaciones y calendario.**
- **Archivos / Finder:** pestañas, iconos, lista, columnas, galería, vista previa, búsqueda, volúmenes, USB, red y papelera.
- **Menús y submenús:** mismos comportamientos con ratón y teclado.

La fuente de esta interfaz está fijada al commit `fdf0818c2bcafbe84e38b420507d60ce3326d619` del repositorio [LordOS](https://github.com/lordbasex/LordOS). La compilación conserva el punto de entrada, los componentes y los tokens originales de Flow; la verificación `scripts/verify-flow-interface-parity.sh` impide que se sustituya por el antiguo prototipo NOVA Glass.

## Qué aporta NOVAOS

El objetivo no es instalar LordOS y cambiarle el nombre. NOVAOS mantiene su propia distribución e identidad y debe conectar la interfaz Flow con servicios propios para hardware, energía, rendimiento, seguridad, almacenamiento, actualizaciones y futuras funciones NOVAAI.

**Estado real de esta preview:** el servidor gráfico, SDK y runtime aún provienen del pin upstream. La integración completa de servicios y optimizaciones de sistema propios de NOVAOS está pendiente de implementación y medición. No se afirma que el motor ya haya sido reescrito por NOVAOS ni que las metas de rendimiento estén certificadas.

## Base técnica y licencias

- Debian GNU/Linux 13 Trixie, amd64.
- Compositor/servidor gráfico Wayland nativo.
- Runtime de interfaz QuickJS y React.
- Flow como capa de experiencia gráfica.
- Firmware y paquetes Debian, sujetos a compatibilidad real del dispositivo.
- Código upstream con licencia MIT; se conservan el aviso de copyright, la licencia y los inventarios de componentes de terceros.

NOVAOS no instala ni activa el repositorio APT de LordOS. La preview utiliza los repositorios Debian configurados hasta que exista una infraestructura firmada propia de NOVAOS.

## Construcción

Clona con submódulos, cambia a `novaos-flow-native` y ejecuta en Debian 13 Trixie amd64:

    git clone --recurse-submodules https://github.com/familiapimini-rgb/NOVAOS.git
    cd NOVAOS
    git checkout novaos-flow-native
    ./scripts/build-novaos-native.sh

Salida: `output/NOVAOS-1.1.0-amd64.iso` y su SHA-256. El límite del medio es 3.5 GB para conservar compatibilidad con memorias USB de 4 GB.

GitHub Actions valida la fidelidad de la interfaz Flow, compila el escritorio y el servidor, construye la ISO e inspecciona el medio antes de publicar una preview.

## Validación

La QA estática comprueba BIOS/UEFI, ISO9660, SquashFS, sesión nativa, bundles Flow y NOVA Access. No sustituye pruebas físicas de arranque, instalación, aceleración gráfica, Wi-Fi, audio, Bluetooth, suspensión, batería, teclado/touchpad ni consumo de memoria.

Los primeros equipos objetivo son el HP All-in-One Ryzen/Vega y, posteriormente, otros equipos x86_64. La compatibilidad se declara solo después de probar el chipset y las funciones reales.

## Filosofía NOVA

NOVAOS busca prolongar la vida útil de computadores modestos con una experiencia gráfica completa, fluida, accesible y eficiente. La optimización debe actuar bajo la interfaz y medirse con datos; no debe recortar arbitrariamente la experiencia Flow ni prometer cifras sin pruebas.
