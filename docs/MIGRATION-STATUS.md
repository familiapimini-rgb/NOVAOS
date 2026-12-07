# NOVAOS Glass migration — estado

## Dirección vigente

NOVAOS desarrolla un escritorio Linux propio inspirado en macOS, Cutefish y la base técnica nativa de LordOS. No pretende copiar literalmente a LordOS ni utilizarlo como una distribución reetiquetada.

El lenguaje visual **NOVA Glass** es original: paleta propia, transparencias, Dock flotante y auto-ocultable, barra superior, controles de ventana, panel rápido y cuatro fondos propios.

## Estado de integración

- [x] Pin de la base nativa Wayland/SDK/runtime fijado.
- [x] Tokens visuales NOVA Glass creados.
- [x] Generación de cuatro wallpapers y miniaturas originales.
- [x] Adaptaciones de la barra, Dock, ventanas, menús, Launchpad y Centro de control.
- [x] Dock con auto-ocultación activada por defecto en sesiones nuevas.
- [x] QA automatizada para comprobar controles nativos y recursos visuales.
- [ ] Ejecutar CI/compilación completa después de la integración Glass.
- [ ] Pruebas visuales de escritorio real con capturas lado a lado y distintos tamaños de pantalla.
- [ ] Medir CPU/GPU/RAM, latencia, energía y temperatura en hardware físico.
- [ ] Separar más los servicios de sistema NOVAOS de la base upstream y validar adaptadores propios.
- [ ] Integrar NOVAAI como función futura opcional.

## Límite técnico

La preview continúa utilizando el compositor, SDK y runtime nativos del commit upstream fijado. NOVAOS aporta su identidad de producto, tema, fondos e integración de distribución. Las optimizaciones de sistema y compatibilidad física aún no deben considerarse certificadas.
