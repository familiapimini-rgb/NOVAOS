# NOVAOS Flow — contrato de fidelidad visual

NOVAOS no tendrá un escritorio visual alternativo llamado NOVA Glass. El escritorio de referencia es **LordOS Flow**, integrado como interfaz nativa sobre la distribución y las futuras optimizaciones de NOVAOS.

## Principio

Mantener el diseño y los comportamientos de Flow de forma completa: mismas proporciones, jerarquía, distribución, controles, menús, ventanas, Dock, Launchpad, panel rápido, notificaciones y experiencia de Archivos. La personalización NOVA no debe convertirse en un rediseño.

## Elementos que deben verse y funcionar

- Barra superior contextual con menú desplegable, aplicación activa, estado, reloj y accesos al panel de control.
- Dock con magnificación, auto-ocultación, estado de aplicaciones, menús contextuales y reordenamiento.
- Launchpad con búsqueda y categorías.
- Centro de control de Flow con Now Playing, volumen y salidas de audio, brillo, Wi-Fi, Bluetooth, apariencia y otros controles disponibles.
- Panel de notificaciones/calendario.
- Gestor de ventanas y marcos, incluida su interacción por ratón y teclado.
- Menús y submenús con navegación por teclado.
- Aplicación Files como Finder: pestañas, vistas de iconos/lista/columnas/galería, vista previa, volúmenes, USB, red y papelera.

## Reglas de fidelidad

1. Los componentes visuales y tokens se toman del commit upstream fijado y se compilan desde el árbol fuente.
2. No se reemplaza el punto de entrada original por JSX propio.
3. No se aplica otra paleta o geometría sobre los tokens de Flow para imponer un diseño diferente.
4. La identidad NOVAOS aparece en el nivel de distribución y en los recursos propios que correspondan, sin alterar la estructura ni las interacciones de Flow.
5. Los controles deben estar conectados a servicios reales. Un control visual no conectado no se considera terminado.
6. Solo se permite degradación de efectos por hardware limitado, accesibilidad o preferencia del usuario, manteniendo el diseño general.

## Verificación

Antes de compilar, `scripts/verify-flow-interface-parity.sh` comprueba que el árbol contiene los componentes Flow y los elementos funcionales clave. Después se deben hacer pruebas de sesión y capturas lado a lado. QA estática del ISO no demuestra por sí sola la fidelidad visual ni la compatibilidad física.

La licencia MIT y los avisos de copyright upstream deben conservarse. Las marcas, logotipos, mascotas y fondos promocionales no se usan como marca NOVAOS.
