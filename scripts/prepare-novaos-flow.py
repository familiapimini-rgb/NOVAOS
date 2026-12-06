#!/usr/bin/env python3
"""Prepare the native desktop engine with NOVAOS Glass visuals and system branding."""
from pathlib import Path
import json, subprocess, shutil

ROOT = Path(__file__).resolve().parents[1]
UP = ROOT / "vendor/upstream/lordos"
PIN = "fdf0818c2bcafbe84e38b420507d60ce3326d619"
if not (UP / ".git").exists() and not (UP / ".git").is_file():
    raise SystemExit("Falta vendor/upstream/lordos; inicializa el submodulo.")
actual = subprocess.check_output(["git", "-C", str(UP), "rev-parse", "HEAD"], text=True).strip()
if actual != PIN:
    raise SystemExit(f"Pin upstream inesperado: {actual}")

def patch(path, pairs):
    p = UP / path
    s = p.read_text(encoding="utf-8")
    for old, new in pairs:
        if old in s:
            s = s.replace(old, new, 1)
        elif new not in s:
            raise SystemExit(f"No se encontro el fragmento esperado en {path}: {old[:90]!r}")
    p.write_text(s, encoding="utf-8")

brand = ROOT / "desktop/nova-brand/nova-mark.svg"
dest = UP / "assets/brand/nova-mark.svg"
dest.parent.mkdir(parents=True, exist_ok=True)
shutil.copy2(brand, dest)

# NOVA Glass: original NOVA palette, wallpapers and glass styling over Flow's native behavior.
theme_tokens = ROOT / "desktop/nova-theme/tokens.js"
if not theme_tokens.is_file():
    raise SystemExit("Falta desktop/nova-theme/tokens.js.")
shutil.copy2(theme_tokens, UP / "themes/default/tokens.js")
wallpaper_source = ROOT / "output/nova-wallpapers"
wallpaper_target = UP / "themes/default/assets"
wallpaper_target.mkdir(parents=True, exist_ok=True)
for wallpaper in ("nova-aurora", "nova-coast", "nova-golden", "nova-forest"):
    for suffix in (".png", "-thumb.png"):
        src = wallpaper_source / (wallpaper + suffix)
        if not src.is_file():
            raise SystemExit(f"Falta recurso gráfico NOVA: {src}")
        shutil.copy2(src, wallpaper_target / src.name)

# Top bar brand: keep Flow's menu structure, system status items and keyboard navigation.
patch("themes/default/components/MenuBar.jsx", [
    ("LordOSGlyph, spotlight", "spotlight"),
    ('label="LordOS"', 'label="NOVAOS"'),
    ("<LordOSGlyph size={16} color={t.menuText} />", "<NovaGlyph size={16} color={t.menuText} />"),
    (": 'LordOS'", ": 'NOVAOS'"),
])
menubar = UP / "themes/default/components/MenuBar.jsx"
s = menubar.read_text(encoding="utf-8")
if "function NovaGlyph(" not in s:
    marker = "// Date and time with the region's format"
    component = """function NovaGlyph({ size = 16, color = '#ffffff' }) {
  return (
    <View style={{ width: size, height: size, borderRadius: size * .29, alignItems: 'center', justifyContent: 'center',
      background: 'linear-gradient(145deg, #a9f4f2, #347cb6)', boxShadow: '0 1px 8px rgba(70,190,215,.35)' }}>
      <Text style={{ fontSize: size * .68, lineHeight: size, fontWeight: 800, color: '#10273a' }}>N</Text>
    </View>
  );
}

"""
    if marker not in s: raise SystemExit("No encuentro el punto de insercion de NovaGlyph.")
    s = s.replace(marker, component + marker, 1)
menubar.write_text(s, encoding="utf-8")
patch("themes/default/components/MenuBar.jsx", [
    ("height: 22, paddingHorizontal: 9, borderRadius: 5", "height: 24, paddingHorizontal: 10, borderRadius: 9"),
    ("paddingHorizontal: 8, backgroundColor: t.menuBg, backdropFilter: `blur(${t.blur}px)`,",
     """paddingHorizontal: 10, backgroundColor: t.menuBg, backdropFilter: `blur(${t.blur}px)`,
        borderBottom: `1px solid ${t.windowBorder}`, boxShadow: '0 3px 18px rgba(2,10,22,.10)',"""),
])

# Dock: keep the upstream drag/reorder/autohide/magnifier logic; draw original NOVA trash artwork.
dock_path = UP / "themes/default/components/Dock.jsx"
s = dock_path.read_text(encoding="utf-8")
function_at = s.find("export function TrashIcon(")
if function_at < 0:
    raise SystemExit("No encuentro TrashIcon en el Dock Flow fijado.")
comment_at = s.rfind("// The Trash:", 0, function_at)
auto_hide_at = s.find("// Auto-hide:", function_at)
if auto_hide_at < 0:
    raise SystemExit("No encuentro el bloque Auto-hide después de TrashIcon.")
start = comment_at if comment_at >= 0 else function_at
trash = """// NOVAOS' own minimal trash artwork; the native Flow Dock behavior remains untouched.
export function TrashIcon({ size: s, full }) {
  const stroke = 'rgba(245,250,255,.96)';
  return (
    <View style={{ width: s, height: s, alignItems: 'center', justifyContent: 'center' }}>
      <View style={{ position: 'absolute', top: s * .12, width: s * .64, height: s * .10,
        borderRadius: s * .05, backgroundColor: stroke }} />
      <View style={{ position: 'absolute', top: s * .055, width: s * .28, height: s * .07,
        borderTopLeftRadius: s * .05, borderTopRightRadius: s * .05, borderWidth: Math.max(1, s * .035),
        borderBottomWidth: 0, borderColor: stroke }} />
      <View style={{ position: 'absolute', top: s * .25, width: s * .50, height: s * .59,
        borderWidth: Math.max(1, s * .04), borderTopWidth: 0, borderColor: stroke,
        borderBottomLeftRadius: s * .11, borderBottomRightRadius: s * .11, alignItems: 'center',
        justifyContent: 'center', flexDirection: 'row', gap: s * .10 }}>
        <View style={{ width: Math.max(1, s * .04), height: s * .34, borderRadius: s, backgroundColor: stroke }} />
        <View style={{ width: Math.max(1, s * .04), height: s * .34, borderRadius: s, backgroundColor: stroke }} />
      </View>
      {full ? <View style={{ position: 'absolute', top: s * .38, width: s * .23, height: s * .08,
        borderRadius: s * .04, backgroundColor: '#69d9e9' }} /> : null}
    </View>
  );
}

"""
s = s[:start] + trash + s[auto_hide_at:]
if "Image" in s:
    s = s.replace("View, Text, Image, screen,", "View, Text, screen,", 1)
dock_path.write_text(s, encoding="utf-8")
patch("themes/default/components/Dock.jsx", [
    ("const GAP = 8, PAD = 9, MARGIN = 6;", "const GAP = 8, PAD = 10, MARGIN = 8;"),
    ("borderRadius: Math.min(20, Math.floor(bar / 2)),", "borderRadius: Math.min(25, Math.floor(bar / 2)),"),
])

# Replace Flow's wallpaper shortlist with NOVA's original nature/city scenes; real media/audio/brightness/network
# controls remain the native Control Center components.
patch("themes/default/components/ControlCenter.jsx", [
    ("const QUICK = ['lumo-celestial', 'crystal-crown', 'royal-flow', 'event-horizon', 'aurora'];",
     "const QUICK = ['nova-aurora', 'nova-coast', 'nova-golden', 'nova-forest'];"),
    ("const W = 340;", "const W = 368;"),
    ("top: ay + top + 6, width: W, borderRadius: 16, overflow: 'hidden',",
     "top: ay + top + 6, width: W, borderRadius: 20, overflow: 'hidden',"),
    ("padding: 12, borderRadius: 12, backgroundColor: t.hover", "padding: 13, borderRadius: 14, backgroundColor: t.hover"),
    ("boxShadow: '0 16px 40px rgba(0,0,0,0.4)',", "boxShadow: '0 22px 58px rgba(1,8,19,.30)',"),
])

# The native traffic lights and window manager stay intact; tune only frame geometry and chrome.
patch("themes/default/components/Window.jsx", [
    ("export const TITLE_H = 40;", "export const TITLE_H = 42;"),
    ("borderRadius: win.fullscreen ? 0 : 12,", "borderRadius: win.fullscreen ? 0 : 15,"),
    ("borderRadius: win.fullscreen ? 0 : 12,", "borderRadius: win.fullscreen ? 0 : 15,"),
])
patch("themes/default/components/Menu.jsx", [
    ("const ROW = 24, SEP_H = 9, HEAD_H = 22;", "const ROW = 27, SEP_H = 10, HEAD_H = 24;"),
    ("paddingVertical: scrolls ? 0 : 5, borderRadius: 9,", "paddingVertical: scrolls ? 0 : 6, borderRadius: 13,"),
])
patch("themes/default/components/Launchpad.jsx", [
    ("backgroundColor: t.effects ? 'rgba(10,10,16,0.35)' : 'rgba(18,18,24,0.94)', backdropFilter: `blur(${t.effects ? 32 : 0}px)`,",
     "backgroundColor: t.effects ? 'rgba(7,17,31,0.34)' : 'rgba(14,27,43,0.96)', backdropFilter: `blur(${t.effects ? 38 : 0}px)`,"),
    ("style={{ marginTop: 48, width: 260 }}>", "style={{ marginTop: 54, width: 340 }}>"),
])
patch("themes/default/index.jsx", [("const MENU_H = 28;", "const MENU_H = 32;")])
patch("sdk/dock.js", [
    ("dockSize: 54,", "dockSize: 50,"),
    ("dockMagnifySize: 86,", "dockMagnifySize: 92,"),
    ("dockAutohide: false,", "dockAutohide: true,"),
])

# Greeter: retain the secure native login protocol and all layout behavior.
greeter_path = UP / "themes/greeter/index.jsx"
s = greeter_path.read_text(encoding="utf-8")
s = s.replace(", settings, LordOSWordmark,\n  lordosWallpapers, findWallpaper, wallpaperSrc, GREETER_WALLPAPER, fs,", ", settings,\n  fs,", 1)
s = s.replace("const LOGIN_BUILTIN = '/usr/share/backgrounds/lordos/motion/crown';", "const LOGIN_BUILTIN = '/usr/share/backgrounds/novaos/motion/aurora';", 1)
s = s.replace("appName: 'LordOS'", "appName: 'NOVAOS'", 1)
old_wall = "src={image || wallpaperSrc(findWallpaper(lordosWallpapers, still || GREETER_WALLPAPER, GREETER_WALLPAPER), d.w * (d.scale || 100) / 100, d.h * (d.scale || 100) / 100) || 'assets/background.jpg'}"
new_wall = "src={image || 'assets/background.jpg'}"
if old_wall in s: s = s.replace(old_wall, new_wall, 1)
elif new_wall not in s: raise SystemExit("No encuentro el fondo del greeter.")
old_logo = """        {/* the LordOS logo: the crown and the wordmark as live text (docs/brand/README.md) */}
        <View style={{ position: 'absolute', left: 0, bottom: 24, width: W, height: 28, alignItems: 'center', justifyContent: 'center' }}>
          <LordOSWordmark size={17} color="#ffffff" />
        </View>"""
new_logo = """        <View style={{ position: 'absolute', left: 0, bottom: 24, width: W, height: 28, alignItems: 'center', justifyContent: 'center' }}>
          <NovaWordmark size={17} />
        </View>"""
if old_logo in s: s = s.replace(old_logo, new_logo, 1)
elif "NovaWordmark size={17}" not in s: raise SystemExit("No encuentro el logotipo del greeter.")
if "function NovaWordmark(" not in s:
    marker = "function Greeter() {"
    component = """function NovaWordmark({ size = 17 }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
      <View style={{ width: size, height: size, borderRadius: size * .30, alignItems: 'center', justifyContent: 'center',
        background: 'linear-gradient(145deg, #8cebf0, #3889bc)' }}>
        <Text style={{ fontSize: size * .68, lineHeight: size, fontWeight: 800, color: '#10273a' }}>N</Text>
      </View>
      <Text style={{ fontSize: size, fontWeight: 700, letterSpacing: 2.2, color: '#ffffff' }}>NOVAOS</Text>
    </View>
  );
}

"""
    if marker not in s: raise SystemExit("No encuentro Greeter() para insertar NOVA.")
    s = s.replace(marker, component + marker, 1)
greeter_path.write_text(s, encoding="utf-8")

# About: keep real system telemetry, but show only NOVAOS branding.
about_path = UP / "apps/about/index.jsx"
s = about_path.read_text(encoding="utf-8")
s = s.replace("wm, LordOSLogo, LordOSWordmark, Lumo, screen,", "wm, screen,", 1)
s = s.replace("export function Icon({ size }) {\n  return <LordOSLogo size={size} />;\n}", """function NovaGlyph({ size = 64 }) {
  return (
    <View style={{ width: size, height: size, borderRadius: size * .28, alignItems: 'center', justifyContent: 'center',
      background: 'linear-gradient(145deg, #8cebf0, #3889bc)', boxShadow: '0 8px 26px rgba(70,190,215,.30)' }}>
      <Text style={{ fontSize: size * .58, lineHeight: size, fontWeight: 800, color: '#10273a' }}>N</Text>
    </View>
  );
}
export function Icon({ size }) { return <NovaGlyph size={size} />; }""", 1)
s = s.replace('<LordOSWordmark size={typeScale.largeTitle} crown={false} />',
              '<Text style={{ fontSize: typeScale.largeTitle, fontWeight: 750, letterSpacing: 2, color: t.text }}>NOVAOS</Text>', 1)
s = s.replace('<Lumo pose="avatar" size={24} />', '<NovaGlyph size={24} />', 1)
if "LordOSLogo" in s or "LordOSWordmark" in s or "<Lumo " in s:
    raise SystemExit("Quedaron marcas visibles en About.")
about_path.write_text(s, encoding="utf-8")

gmeta = UP / "themes/greeter/theme.json"
meta = json.loads(gmeta.read_text(encoding="utf-8"))
meta["name"] = "NOVA Access"
meta["description"] = "Pantalla segura de acceso de NOVAOS; utiliza el gestor de sesiones nativo."
gmeta.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

for p in (UP / "assets/locales").glob("*/about.json"):
    try: data = json.loads(p.read_text(encoding="utf-8"))
    except Exception: continue
    def walk(x):
        if isinstance(x, dict):
            for k, v in x.items(): x[k] = walk(v)
            return x
        if isinstance(x, list): return [walk(v) for v in x]
        if isinstance(x, str): return x.replace("LordOS", "NOVAOS")
        return x
    data = walk(data)
    if "codeVerifiedNote" in data: data["codeVerifiedNote"] = "Componentes informados por el motor · {count}"
    if "codeDevNote" in data: data["codeDevNote"] = data["codeDevNote"].replace("NOVAOS", "el motor nativo")
    p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

# NOVA-authored boot splash and GRUB artwork.
gen = UP / "tools/boot/gen-boot-assets.py"
s = gen.read_text(encoding="utf-8")
s = s.replace('CROWN = os.path.join(ROOT, "assets/brand/crown.svg")', 'NOVA_MARK = os.path.join(ROOT, "assets/brand/nova-mark.svg")', 1)
s = s.replace('LOGO = os.path.join(ROOT, "assets/brand/logo-horizontal-dark.svg")', 'LOGO = None  # NOVA wordmark is generated locally below.', 1)
a = s.index("def wordmark_svg():")
b = s.index("\ndef bar(", a)
fn = """def wordmark_svg():
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 562 126" width="562" height="126">'
            '<text x="281" y="91" text-anchor="middle" font-family="DejaVu Sans, sans-serif" '
            'font-size="76" font-weight="700" letter-spacing="5" fill="#EAFBFF">NOVAOS</text></svg>')

"""
s = s[:a] + fn + s[b+1:]
s = s.replace('render_file(CROWN, p("crown"), 112 * s)', 'render_file(NOVA_MARK, p("nova-mark"), 112 * s)')
s = s.replace('render_file(CROWN, os.path.join(GRUB, "crown.png"), 96)', 'render_file(NOVA_MARK, os.path.join(GRUB, "nova-mark.png"), 96)')
s = s.replace('img("crown")', 'img("nova-mark")').replace('place("crown",', 'place("nova-mark",')
s = s.replace('BG_TOP, BG_BOTTOM = "#12122A", "#0B0B1C"', 'BG_TOP, BG_BOTTOM = "#0E2740", "#071725"')
s = s.replace('VIOLET, LILAC = "#6E4BFF", "#B46CFF"', 'VIOLET, LILAC = "#36BBD0", "#8CEBF0"')
gen.write_text(s, encoding="utf-8")

ply = UP / "tools/boot/plymouth/lordos/lordos.script"
s = ply.read_text(encoding="utf-8")
s = s.replace('crown_image = img("crown")', 'mark_image = img("nova-mark")', 1).replace("crown_image", "mark_image")
s = s.replace("crown = Sprite(mark_image)", "mark = Sprite(mark_image)").replace("crown.SetPosition", "mark.SetPosition")
s = s.replace("Window.SetBackgroundTopColor(0.071, 0.071, 0.165)", "Window.SetBackgroundTopColor(0.055, 0.153, 0.251)")
s = s.replace("Window.SetBackgroundBottomColor(0.043, 0.043, 0.110)", "Window.SetBackgroundBottomColor(0.027, 0.090, 0.145)")
ply.write_text(s, encoding="utf-8")

grub = UP / "tools/iso/grub/lordos/theme.txt"
s = grub.read_text(encoding="utf-8").replace('file = "crown.png"', 'file = "nova-mark.png"', 1)
s = s.replace('#0B0B1C', '#071725').replace('#6F6C93', '#75BFCB')
grub.write_text(s, encoding="utf-8")

# User-facing ISO name/hostname while keeping engine service identifiers compatible.
build = UP / "tools/iso/build.sh"
s = build.read_text(encoding="utf-8")
repls = [
 ('echo "== LordOS $VERSION: live ISO in $WORK"', 'echo "== NOVAOS $VERSION: live ISO in $WORK"'),
 ('echo lordos-live > "$CH/etc/hostname"', 'echo novaos-live > "$CH/etc/hostname"'),
 ("127.0.1.1\\tlordos-live", "127.0.1.1\\tnovaos-live"),
 ('-c "LordOS" -G sudo', '-c "NOVAOS" -G sudo'),
 ('menuentry "LordOS $VERSION', 'menuentry "NOVAOS $VERSION'),
 ('-volid LORDOS_LIVE', '-volid NOVAOS_LIVE'),
]
for old, new in repls:
    if old not in s and new not in s: raise SystemExit(f"ISO branding no encontrada: {old}")
    s = s.replace(old, new)
line = 'echo novaos-live > "$CH/etc/hostname"'
if 'PRETTY_NAME="NOVAOS 1.2.0' not in s:
    addition = line + """
cat > "$CH/etc/os-release" <<'EOF'
NAME="NOVAOS"
PRETTY_NAME="NOVAOS 1.2.0 (Debian GNU/Linux 13 Trixie)"
ID=debian
ID_LIKE=debian
VERSION_ID="1.2"
VERSION="1.2.0 (Debian 13 Trixie)"
VERSION_CODENAME=trixie
DEBIAN_CODENAME=trixie
HOME_URL="https://github.com/familiapimini-rgb/NOVAOS"
SUPPORT_URL="https://github.com/familiapimini-rgb/NOVAOS/issues"
BUG_REPORT_URL="https://github.com/familiapimini-rgb/NOVAOS/issues"
EOF
printf 'NOVAOS_VERSION=1.2.0\\nNOVAOS_BASE=Debian-13-Trixie\\n' > "$CH/etc/novaos-release"
"""
    s = s.replace(line, addition, 1)
build.write_text(s, encoding="utf-8")

# Do not install upstream Lumo mascot or LordOS-branded wallpaper collections.
mk = UP / "tools/iso/mkdeb.sh"
s = mk.read_text(encoding="utf-8")
old_copy = 'cp -r assets/fonts assets/locales assets/shell assets/icons assets/mascot assets/monitor assets/help assets/fw assets/cleaner assets/webapps assets/geo assets/desktops assets/cloud assets/flatpak assets/studio assets/ai "$L/assets/"'
new_copy = 'cp -r assets/fonts assets/locales assets/shell assets/icons assets/monitor assets/help assets/fw assets/cleaner assets/webapps assets/geo assets/desktops assets/cloud assets/flatpak assets/studio assets/ai "$L/assets/"\n# NOVAOS does not ship upstream mascot/crown artwork. The Dock trash icon is drawn by NOVA Flow.'
if old_copy in s: s = s.replace(old_copy, new_copy, 1)
elif new_copy not in s: raise SystemExit("No encuentro el bloque de recursos de mkdeb.")
old_wall = '''# the wallpaper collection (assets/wallpapers/README.md): once, in the standard place for desktop
# backgrounds; lord-server reaches it as asset:wallpapers/… through the link. Only the JPEGs, the
# thumbnails and the README (index.json is bundled into the SDK at build time); motion.json and the built-in
# moving wallpaper (docs/WALLPAPERS.md).
install -d "$PKG/usr/share/backgrounds/lordos"
( cd assets/wallpapers && find . -name '*.jpg' -o -name README.md -o -name motion.json -o -name '*.mp4' ) | while read -r f; do
    install -D -m 644 "assets/wallpapers/$f" "$PKG/usr/share/backgrounds/lordos/$f"
done
ln -s /usr/share/backgrounds/lordos "$L/assets/wallpapers"
'''
if old_wall in s:
    s = s.replace(old_wall, "# NOVAOS wallpapers are provided by the NOVA theme; upstream LordOS brand wallpapers are not packaged.\n", 1)
elif "upstream LordOS brand wallpapers are not packaged" not in s:
    raise SystemExit("No encuentro el bloque real de fondos del paquete upstream.")

# Remove the separate LordOS-brand wallpaper stanza from the generated package copyright file.
# The MIT and all third-party license notices stay intact.
wall_marker = "Files: usr/share/backgrounds/lordos/*"
wall_start = s.find(wall_marker)
if wall_start >= 0:
    wall_end = s.find("\n\n", wall_start)
    if wall_end < 0:
        raise SystemExit("No encuentro el final de la entrada de copyright de fondos LordOS.")
    s = s[:wall_start] + s[wall_end + 2:]
elif wall_marker in s:
    raise SystemExit("No pude retirar el bloque de copyright de los fondos LordOS.")

# Never enable or ship the LordOS APT repository in NOVAOS. Until NOVAOS has its own signed
# repository, installed systems use Debian's configured repositories only.
repo_install = """install -D -m 644 packaging/apt/lordos.sources "$L/apt/lordos.sources"
install -D -m 644 packaging/keys/lordos-archive-keyring.gpg "$PKG/usr/share/keyrings/lordos-archive-keyring.gpg"
"""
if repo_install in s:
    s = s.replace(repo_install, "# NOVAOS preview: no upstream LordOS APT repository or signing key is installed.\n", 1)
elif "packaging/apt/lordos.sources" in s or "packaging/keys/lordos-archive-keyring.gpg" in s:
    raise SystemExit("No pude retirar la inclusión del repositorio APT LordOS.")

repo_postinst = """# the LordOS repository: added when missing, so an administrator's edit (Enabled: no) is kept; not a
# conffile, so removing the package also removes it and apt keeps working (docs/UPDATES.md)
if [ "$1" = configure ] && [ ! -e /etc/apt/sources.list.d/lordos.sources ] && [ -d /etc/apt/sources.list.d ]; then
    install -m 644 /usr/lib/lordos/apt/lordos.sources /etc/apt/sources.list.d/lordos.sources
fi
"""
if repo_postinst in s:
    s = s.replace(repo_postinst, "# NOVAOS does not add an upstream package repository during configuration.\n", 1)
elif "/etc/apt/sources.list.d/lordos.sources" in s and "NOVAOS does not add an upstream package repository" not in s:
    raise SystemExit("No pude retirar la activación automática del repositorio LordOS.")

repo_postrm = """# without the package its key is gone: take the repository out of apt's sources too
if [ "$1" = remove ] || [ "$1" = purge ]; then rm -f /etc/apt/sources.list.d/lordos.sources; fi
"""
if repo_postrm in s:
    s = s.replace(repo_postrm, "# No upstream APT source is installed by NOVAOS.\n", 1)
elif "rm -f /etc/apt/sources.list.d/lordos.sources" in s:
    s = s.replace('if [ "$1" = remove ] || [ "$1" = purge ]; then rm -f /etc/apt/sources.list.d/lordos.sources; fi\n', "", 1)

mk.write_text(s, encoding="utf-8")

print("NOVAOS Flow branding prepared.")
