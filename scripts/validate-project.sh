#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"
required=(README.md LICENSE auto/config config/package-lists/novaos.list.chroot
 config/hooks/live/0100-novaos-system.hook.chroot scripts/build-iso.sh
 scripts/test-live-iso.sh scripts/measure-idle.sh)
for f in "${required[@]}"; do [[ -s "$f" ]] || { echo "Falta: $f" >&2; exit 1; }; done
for f in auto/config config/hooks/live/*.hook.chroot; do sh -n "$f"; done
for f in scripts/*.sh; do bash -n "$f"; done
grep -Eq '^plank$' config/package-lists/novaos.list.chroot
grep -Eq '^tint2$' config/package-lists/novaos.list.chroot
grep -Eq '^picom$' config/package-lists/novaos.list.chroot
grep -Eq '^netsurf-gtk$' config/package-lists/novaos.list.chroot
grep -Fq 'NOVA-Glass' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'zoom-enabled true' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'blur-background = true' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'Instalar NOVAOS,su-to-root -X -c /usr/sbin/debian-installer-launcher' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'theme "'\''NOVA-Glass'\''"' config/hooks/live/0100-novaos-system.hook.chroot
 grep -Fq 'gsub(/%/,"",$4); print $4' config/hooks/live/0100-novaos-system.hook.chroot
python3 - <<'PY'
import re
from pathlib import Path
s=Path("config/hooks/live/0100-novaos-system.hook.chroot").read_text()
for marker in ("nova-status", "nova-finder", "nova-browser", "nova-settings",
               "nova-power-menu", "nova-profile", "NOVA-Glass"):
    if marker not in s:
        raise SystemExit("Falta integración: "+marker)
packages=Path("config/package-lists/novaos.list.chroot").read_text()
if not re.search(r"^debian-installer-launcher$", packages, re.M):
    raise SystemExit("No se incluyó Debian Installer Launcher en el medio Live")
print("NOVA components, glass profile and installer markers: OK")
PY
echo "NOVAOS project validation: PASS"
