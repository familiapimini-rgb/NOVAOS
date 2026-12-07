#!/usr/bin/env bash
set -Eeuo pipefail
OUT="\${1:-novaos-idle-\$(date +%Y%m%d-%H%M%S).txt}"
{
  echo "NOVAOS idle measurement"; date --iso-8601=seconds
  echo "=== OS ==="; cat /etc/novaos-release 2>/dev/null || true; uname -a
  echo "=== RAM ==="; free -m; grep -E 'MemTotal|MemAvailable|Buffers|Cached|SwapTotal|SwapFree' /proc/meminfo
  echo "=== Desktop processes ==="; pgrep -a -x labwc || true; pgrep -a -x waybar || true
  echo "=== CPU snapshot ==="; top -b -n 1 | head -8
  echo "=== Top resident processes (KiB) ==="; ps -eo pid,comm,rss --sort=-rss | head -20
} | tee "$OUT"
echo "Informe guardado: $OUT"
