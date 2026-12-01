#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"
required=(README.md LICENSE auto/config config/package-lists/novaos.list.chroot
 config/hooks/live/0100-novaos-system.hook.chroot
 config/hooks/live/0200-novaos-desktop-completion.hook.chroot
 config/hooks/live/0300-novaos-golden-gate.hook.chroot
 scripts/build-iso.sh scripts/test-live-iso.sh scripts/measure-idle.sh)
for f in "${required[@]}"; do [[ -s "$f" ]] || { echo "Falta: $f" >&2; exit 1; }; done
for f in auto/config config/hooks/live/*.hook.chroot; do sh -n "$f"; done
for f in scripts/*.sh; do bash -n "$f"; done

packages=(plank tint2 picom netsurf-gtk hardinfo2 slick-greeter light-locker yad
 network-manager network-manager-gnome pipewire pipewire-pulse wireplumber
 pavucontrol brightnessctl lxpolkit plymouth plymouth-themes)
for p in "${packages[@]}"; do
  grep -Eq "^$p$" config/package-lists/novaos.list.chroot || {
    echo "Falta paquete requerido: $p" >&2; exit 1;
  }
done

grep -Fq 'position_mode = pointer' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'panel_size = 100% 28' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'greeter-session=slick-greeter' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'wpctl set-volume @DEFAULT_AUDIO_SINK@' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'nm-applet' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'hardinfo2' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'nova-control-center' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'FillStartColor=232;;242;;250;;145' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'zoom-enabled true' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'blur-background = true' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'NOVA-Glass' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'Theme=nova-golden-gate' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'Plymouth.SetBootProgressFunction' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'MODE=auto' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'icon-size "$ICON"' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'nova-personalize' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'background=/usr/share/backgrounds/novaos/nova-golden-gate.png' config/hooks/live/0300-novaos-golden-gate.hook.chroot

python3 - <<'PY'
from pathlib import Path
import re
hook=(Path("config/hooks/live/0200-novaos-desktop-completion.hook.chroot").read_text() + "\n" + Path("config/hooks/live/0300-novaos-golden-gate.hook.chroot").read_text())
for marker in ("nova-volume", "nova-brightness", "nova-network", "nova-hardware",
               "nova-control-center", "nova-personalize", "nova-golden-gate", "startup.wav", "slick-greeter", "light-locker",
               "pipewire.socket", "lxpolkit", "position_mode = pointer"):
    if marker not in hook:
        raise SystemExit("Falta integración de escritorio: " + marker)
packages=Path("config/package-lists/novaos.list.chroot").read_text()
for package in ("hardinfo2", "slick-greeter", "light-locker", "yad", "pipewire-pulse"):
    if not re.search(r"^" + re.escape(package) + r"$", packages, re.M):
        raise SystemExit("Falta paquete: " + package)
# Ensure ISO QA assertions match the final (last-applied) desktop hook, not an older base hook.
final_hook=Path("config/hooks/live/0300-novaos-golden-gate.hook.chroot").read_text()
iso_test=Path("scripts/test-live-iso.sh").read_text()
def final_heredoc(target):
    marker=f"cat > {target} <<'EOF'"+chr(10)
    blocks=re.findall(re.escape(marker)+r"(.*?)"+chr(10)+r"EOF", final_hook, re.S)
    if not blocks:
        raise SystemExit("No se encontró configuración final generada: "+target)
    return blocks[-1]
greeter=final_heredoc("/etc/lightdm/slick-greeter.conf")
tint2=final_heredoc("/etc/skel/.config/tint2/nova-bar.conf")
background=re.search(r"^background=(.+)$", greeter, re.M)
panel_size=re.search(r"^panel_size = (.+)$", tint2, re.M)
if not background or not panel_size:
    raise SystemExit("La configuración final de Slick Greeter o Tint2 está incompleta")
for setting in ("background="+background.group(1), "panel_size = "+panel_size.group(1)):
    if f"grep -Fq '{setting}'" not in iso_test:
        raise SystemExit("La QA de ISO no coincide con la configuración final: "+setting)
if "nova-glass.png" in iso_test:
    raise SystemExit("La QA aún contiene una referencia obsoleta a nova-glass.png")
print("ISO QA assertions match final Slick Greeter wallpaper and Tint2 panel height: OK")
print("NOVA hardware controls, network, audio, lock screen and glass menu: OK")
PY

echo "NOVAOS project validation: PASS"
