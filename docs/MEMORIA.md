# Presupuesto de RAM

Objetivo: escritorio NOVA en reposo por debajo de 1 GiB; meta inicial de ingeniería 500–700 MiB. No está certificado aún.

Se minimizan servicios residentes: no se incluye escritorio GNOME/KDE/XFCE, indexador, sincronizador cloud, telemetría ni servicios de IA. El dock, la barra y el menú son componentes ligeros. NetSurf es el navegador incluido.

## Protocolo
1. Arrancar Live y después repetir con instalación en disco.
2. Esperar 120 segundos tras abrir sesión.
3. No abrir navegador.
4. Guardar `free -m`, `/proc/meminfo` y `ps -eo pid,comm,rss --sort=-rss | head -25`.
5. Anotar RAM física, CPU, GPU, resolución, perfil y si Picom usa blur.
6. Repetir tres veces y reportar promedio/rango.

No se anunciará “700 MB” como consumo medido hasta contar con registros de hardware real.
