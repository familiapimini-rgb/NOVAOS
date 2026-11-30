#!/usr/bin/env bash
set -Eeuo pipefail
OUT="${1:-novaos-idle-$(date +%Y%m%d-%H%M%S).txt}"
{
  echo "NOVAOS idle measurement"
  date --iso-8601=seconds
  echo "=== OS ==="
  cat /etc/novaos-release 2>/dev/null || true
  uname -a
  echo "=== RAM ==="
  free -m
  grep -E 'MemTotal|MemAvailable|Buffers|Cached|SwapTotal|SwapFree' /proc/meminfo
  echo "=== Picom ==="
  pgrep -a picom || true
  echo "=== Processes RSS KiB ==="
  ps -eo pid,comm,rss --sort=-rss | head -25
} | tee "$OUT"
echo "Informe guardado: $OUT"
