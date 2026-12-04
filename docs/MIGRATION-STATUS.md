# NOVAOS native Flow migration — estado

## Decisión vigente

El escritorio anterior basado en Openbox, Plank, Tint2 y Picom queda archivado como prototipo legado. No es la arquitectura de la preview Flow.

La interfaz objetivo es **LordOS Flow completa**, no el prototipo NOVA Glass ni una reimplementación parcial. NOVAOS conserva barra, Dock, gestor de ventanas, menús, Launchpad, Control Center, notificaciones, calendario y Files/Finder desde el pin revisado de Flow.

## Fuente y compilación

- Submódulo: `vendor/upstream/lordos`
- Commit: `fdf0818c2bcafbe84e38b420507d60ce3326d619`
- Licencia del código propio upstream: MIT, con avisos e inventario de terceros conservados.
- Constructor: `scripts/build-nova-theme.sh`
- Verificación: `scripts/verify-flow-interface-parity.sh`

La compilación usa el entry point, componentes y tokens originales de Flow. La identidad de producto NOVAOS se adapta por separado. El antiguo `desktop/nova-theme/index.jsx` y sus tokens ya no forman parte del flujo de compilación.

## Estado real

- [x] Submódulo y commit upstream fijados.
- [x] Construcción nativa Wayland/QuickJS/React integrada en la preview.
- [x] Flow original definido como la interfaz única.
- [x] Retirado el prototipo visual paralelo NOVA Glass.
- [x] QA automatizada añadida para componentes Flow y controles críticos.
- [ ] Ejecutar y aprobar CI después del cambio de paridad.
- [ ] Conectar y validar servicios de hardware/audio/red/brillo/energía bajo integración NOVAOS.
- [ ] Implementar y medir las optimizaciones de rendimiento propias de NOVAOS.
- [ ] Pruebas físicas de GPU, Wi-Fi, Bluetooth, audio, suspensión, teclado/touchpad y RAM.
- [ ] Integrar NOVAAI como función futura opcional.

## Límite

La preview actual sigue usando el servidor, SDK y runtime del pin upstream. No se debe anunciar todavía un motor de sistema NOVAOS independiente ni cifras de eficiencia certificadas. La compilación correcta de una ISO y la QA estática no sustituyen las pruebas de hardware real.
