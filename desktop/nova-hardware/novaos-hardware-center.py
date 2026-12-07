#!/usr/bin/env python3
"""NOVAOS Hardware Center: inventory, signed-driver updates and safe platform tuning."""

from __future__ import annotations

import os
import platform
import re
import shutil
import subprocess
import threading
from pathlib import Path

import gi
gi.require_version("Gtk", "4.0")
from gi.repository import Gtk, GLib


FIRMWARE_PACKAGES = [
    "firmware-amd-graphics",
    "firmware-misc-nonfree",
    "firmware-iwlwifi",
    "firmware-realtek",
    "firmware-atheros",
    "firmware-brcm80211",
    "firmware-mediatek",
    "firmware-intel-graphics",
    "firmware-sof-signed",
    "firmware-intel-sound",
    "wireless-regdb",
    "bluez-firmware",
    "intel-microcode",
    "mesa-vulkan-drivers",
    "libgl1-mesa-dri",
]
KERNEL_PACKAGE = "linux-image-amd64"


def read_file(path: str, default: str = "No disponible") -> str:
    try:
        return Path(path).read_text(encoding="utf-8", errors="replace").strip()
    except (OSError, UnicodeError):
        return default


def command_output(argv: list[str], timeout: int = 10) -> str:
    if not shutil.which(argv[0]):
        return f"{argv[0]}: no está instalado."
    try:
        result = subprocess.run(argv, capture_output=True, text=True, timeout=timeout, check=False)
        output = (result.stdout or "").strip()
        error = (result.stderr or "").strip()
        if output and error:
            return output + "\n\n" + error
        return output or error or f"Finalizó con código {result.returncode}."
    except (OSError, subprocess.TimeoutExpired) as exc:
        return f"No se pudo ejecutar {' '.join(argv)}: {exc}"


def cpu_model() -> str:
    return command_output([
        "awk", "-F:", '/model name/ {gsub(/^ /, "", $2); print $2; exit}', "/proc/cpuinfo"
    ], timeout=3)


def dmi_value(name: str) -> str:
    return read_file(f"/sys/class/dmi/id/{name}")


def wifi_inventory() -> str:
    details = []
    for tool in (["iw", "dev"], ["rfkill", "list"]):
        details.append(command_output(tool, timeout=5))
    return "\n\n".join(details)


def hardware_report() -> str:
    sections = [
        ("Sistema y CPU", command_output(["lscpu"])),
        ("PCI / controladores cargados", command_output(["lspci", "-nnk"], timeout=15)),
        ("USB", command_output(["lsusb"], timeout=10)),
        ("Wi-Fi / radio", wifi_inventory()),
        ("Módulos del kernel", command_output(["lsmod"], timeout=10)),
        ("Firmware UEFI y Secure Boot", "\n".join([
            f"Fabricante: {dmi_value('bios_vendor')}",
            f"Versión BIOS: {dmi_value('bios_version')}",
            f"Fecha BIOS: {dmi_value('bios_date')}",
            f"Producto: {dmi_value('product_name')}",
            f"Fabricante del sistema: {dmi_value('sys_vendor')}",
            f"Modo UEFI: {'sí' if Path('/sys/firmware/efi').exists() else 'no / BIOS heredado'}",
            command_output(["mokutil", "--sb-state"]),
        ])),
        ("TPM", command_output(["tpm2_getcap", "properties-fixed"], timeout=10)),
    ]
    return "\n\n".join(f"══ {title} ══\n{body}" for title, body in sections)


def temperatures() -> str:
    values: list[str] = []
    for zone in sorted(Path("/sys/class/thermal").glob("thermal_zone*")):
        zone_type = read_file(str(zone / "type"), "thermal")
        raw = read_file(str(zone / "temp"), "")
        if raw.isdigit():
            values.append(f"{zone_type}: {int(raw) / 1000:.1f} °C")
    if shutil.which("sensors"):
        result = command_output(["sensors"], timeout=5)
        if result and "No sensors found" not in result:
            values.append(result)
    return "\n".join(dict.fromkeys(values)) or "No se detectaron sensores térmicos legibles."


def cooling_report() -> str:
    """Read fan RPM and temperatures exposed by hwmon; never write PWM controls."""
    rows: list[str] = []
    for device in sorted(Path("/sys/class/hwmon").glob("hwmon*")):
        name = read_file(str(device / "name"), "hwmon")
        for fan_path in sorted(device.glob("fan*_input")):
            raw = read_file(str(fan_path), "")
            if raw.isdigit():
                label = fan_path.name.removesuffix("_input")
                label_text = read_file(str(device / f"{label}_label"), label)
                rows.append(f"{name} · {label_text}: {raw} RPM")
        for temp_path in sorted(device.glob("temp*_input")):
            raw = read_file(str(temp_path), "")
            if raw.isdigit():
                label = temp_path.name.removesuffix("_input")
                label_text = read_file(str(device / f"{label}_label"), label)
                rows.append(f"{name} · {label_text}: {int(raw) / 1000:.1f} °C")
    if shutil.which("sensors"):
        sensor_text = command_output(["sensors"], timeout=5)
        if sensor_text and "No sensors found" not in sensor_text and "not installed" not in sensor_text:
            rows.append(sensor_text)
    if not rows:
        return (
            "El kernel/EC no expone RPM ni controles de ventilador legibles en hwmon.\n"
            "La refrigeración continúa bajo control del firmware/EC del portátil.\n"
            "NOVAOS no fuerza PWM ni instala controladores de ventilador no verificados."
        )
    return "\n".join(rows) + (
        "\n\nLectura únicamente. NOVAOS no escribe PWM ni modifica el controlador EC."
    )


def memory_report() -> str:
    lines = []
    try:
        info = {}
        for line in Path("/proc/meminfo").read_text().splitlines():
            match = re.match(r"^(\w+):\s+(\d+)\s+kB", line)
            if match:
                info[match.group(1)] = int(match.group(2))
        for key, label in (
            ("MemTotal", "RAM total"),
            ("MemAvailable", "RAM disponible"),
            ("Cached", "Caché de archivos"),
            ("Buffers", "Buffers"),
            ("SwapTotal", "Swap total"),
            ("SwapFree", "Swap libre"),
        ):
            if key in info:
                lines.append(f"{label}: {info[key] / 1024:.0f} MiB")
    except OSError as exc:
        lines.append(f"No se pudo leer /proc/meminfo: {exc}")
    lines.extend(["", "ZRAM:", command_output(["zramctl"], timeout=5), "",
                  "Presión de memoria (PSI):", read_file("/proc/pressure/memory")])
    return "\n".join(lines)


def powercap_paths() -> tuple[Path | None, Path | None]:
    for root in sorted(Path("/sys/class/powercap").glob("intel-rapl:*")):
        if root.name.count(":") != 1:
            continue
        constraints = {}
        for index in range(8):
            name = read_file(str(root / f"constraint_{index}_name"), "")
            if name:
                constraints[name.lower()] = index
        long_idx = next((v for k, v in constraints.items() if "long" in k), 0)
        short_idx = next((v for k, v in constraints.items() if "short" in k), 1)
        long_file = root / f"constraint_{long_idx}_power_limit_uw"
        short_file = root / f"constraint_{short_idx}_power_limit_uw"
        if long_file.exists() and short_file.exists():
            return long_file, short_file
    return None, None


def power_report() -> str:
    pl1_path, pl2_path = powercap_paths()
    if not pl1_path or not pl2_path:
        return "No se encontró una interfaz Intel RAPL escribible. Los límites de potencia se muestran como no disponibles."
    try:
        pl1 = int(pl1_path.read_text().strip()) / 1_000_000
        pl2 = int(pl2_path.read_text().strip()) / 1_000_000
        return f"PL1 actual: {pl1:.1f} W\nPL2 actual: {pl2:.1f} W\nRuta de control: {pl1_path.parent}"
    except (OSError, ValueError) as exc:
        return f"No se pudieron leer los límites de potencia: {exc}"


class HardwareCenter(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="org.novaos.HardwareCenter")
        self.window = None
        self.log_buffer = None
        self.summary_label = None
        self.hardware_view = None
        self.cooling_view = None
        self.memory_view = None
        self.power_view = None
        self.pl1_spin = None
        self.pl2_spin = None
        self.persist_check = None

    def do_activate(self):
        if self.window:
            self.window.present()
            return

        self.window = Gtk.ApplicationWindow(application=self)
        self.window.set_title("NOVA Hardware Center")
        self.window.set_default_size(1050, 720)

        css = Gtk.CssProvider()
        css.load_from_data(b"""
            window { background: #0d1a2a; color: #edf6ff; }
            headerbar { background: rgba(22, 43, 66, .96); border-bottom: 1px solid rgba(160, 210, 238, .18); }
            notebook > header { background: #13263a; }
            notebook tab { padding: 10px 16px; }
            .nova-card { background: rgba(26, 48, 71, .78); border: 1px solid rgba(170, 214, 240, .16); border-radius: 16px; padding: 16px; }
            .nova-heading { font-size: 18px; font-weight: 700; color: #f1f8ff; }
            .nova-muted { color: #a9bfd3; }
            button { min-height: 36px; border-radius: 10px; padding: 6px 13px; }
            textview, textview text { background: #101f30; color: #dcecff; }
            spinbutton { min-height: 34px; }
        """)
        Gtk.StyleContext.add_provider_for_display(
            self.window.get_display(), css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

        root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        self.window.set_child(root)

        header = Gtk.HeaderBar()
        header.set_title_widget(Gtk.Label(label="NOVA Hardware Center"))
        refresh_button = Gtk.Button(label="Actualizar detección")
        refresh_button.connect("clicked", lambda _b: self.refresh_all())
        header.pack_end(refresh_button)
        root.append(header)

        notebook = Gtk.Notebook()
        notebook.set_hexpand(True)
        notebook.set_vexpand(True)
        root.append(notebook)

        notebook.append_page(self.build_summary_page(), Gtk.Label(label="Resumen"))
        notebook.append_page(self.build_hardware_page(), Gtk.Label(label="Hardware y drivers"))
        notebook.append_page(self.build_performance_page(), Gtk.Label(label="Temperatura y CPU"))
        notebook.append_page(self.build_memory_page(), Gtk.Label(label="RAM y caché"))
        notebook.append_page(self.build_cooling_page(), Gtk.Label(label="Ventiladores"))
        notebook.append_page(self.build_firmware_page(), Gtk.Label(label="BIOS / UEFI"))

        self.log_buffer = Gtk.TextBuffer()
        self.log_view = Gtk.TextView(buffer=self.log_buffer)
        self.log_view.set_editable(False)
        self.log_view.set_cursor_visible(False)
        self.log_view.set_monospace(True)
        self.log_view.set_wrap_mode(Gtk.WrapMode.WORD_CHAR)
        log_scroll = Gtk.ScrolledWindow()
        log_scroll.set_min_content_height(100)
        log_scroll.set_max_content_height(150)
        log_scroll.set_child(self.log_view)
        root.append(log_scroll)

        self.refresh_all()
        self.window.present()

    def card(self, title: str, body: str) -> Gtk.Box:
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        box.add_css_class("nova-card")
        heading = Gtk.Label(label=title, xalign=0)
        heading.add_css_class("nova-heading")
        message = Gtk.Label(label=body, xalign=0, wrap=True, selectable=True)
        message.add_css_class("nova-muted")
        box.append(heading)
        box.append(message)
        return box

    def text_view(self, initial: str = "") -> Gtk.TextView:
        buffer = Gtk.TextBuffer()
        buffer.set_text(initial)
        view = Gtk.TextView(buffer=buffer)
        view.set_editable(False)
        view.set_cursor_visible(False)
        view.set_monospace(True)
        view.set_wrap_mode(Gtk.WrapMode.WORD_CHAR)
        return view

    def scroll_page(self, content: Gtk.Widget) -> Gtk.ScrolledWindow:
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        for side in ("top", "bottom", "start", "end"):
            getattr(box, f"set_margin_{side}")(16)
        box.append(content)
        scroll = Gtk.ScrolledWindow()
        scroll.set_child(box)
        return scroll

    def build_summary_page(self):
        page = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        for side in ("top", "bottom", "start", "end"):
            getattr(page, f"set_margin_{side}")(18)
        self.summary_label = Gtk.Label(
            label=f"{dmi_value('product_name')}\nCPU: {cpu_model()}\nKernel: {platform.release()}\nSistema: {platform.machine()}",
            xalign=0, wrap=True, selectable=True,
        )
        self.summary_label.add_css_class("nova-heading")
        page.append(self.card(
            "NOVA detecta el equipo",
            "Inventario de CPU, gráficos, Wi-Fi, Bluetooth, controladores PCI/USB, firmware UEFI, temperaturas y funciones de seguridad."
        ))
        page.append(self.summary_label)
        page.append(self.card(
            "Actualizaciones seguras",
            "NOVA utiliza paquetes y firmware de Debian. El kernel de juego se instala desde trixie-backports como paquete firmado por Debian; no se inyectan módulos Wi-Fi externos sin firmar."
        ))
        return self.scroll_page(page)

    def build_hardware_page(self):
        outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        button = Gtk.Button(label="Escanear todos los dispositivos")
        button.connect("clicked", lambda _b: self.refresh_hardware())
        outer.append(button)
        self.hardware_view = self.text_view()
        scroll = Gtk.ScrolledWindow()
        scroll.set_vexpand(True)
        scroll.set_child(self.hardware_view)
        outer.append(scroll)
        identify = Gtk.Button(label="Identificar drivers por IDs PCI/USB")
        identify.connect("clicked", lambda _b: self.run_async([["/usr/libexec/novaos-driver-manager", "scan"]], "Diagnóstico de hardware y búsqueda por IDs"))
        outer.append(identify)
        versions = Gtk.Button(label="Comparar versiones instaladas con las oficiales")
        versions.connect("clicked", lambda _b: self.run_async([["/usr/libexec/novaos-driver-manager", "versions"]], "Comparación de versiones de drivers y firmware"))
        outer.append(versions)
        manual = Gtk.Button(label="Guía de drivers sin instalación automática")
        manual.connect("clicked", lambda _b: self.run_async([["/usr/libexec/novaos-driver-manager", "manual-guide"]], "Guía manual segura por ID de dispositivo"))
        outer.append(manual)
        update = Gtk.Button(label="Buscar y actualizar drivers compatibles")
        update.connect("clicked", self.update_drivers)
        outer.append(update)
        outer.append(self.card(
            "Canales técnicos de confianza",
            "Debian APT firmado, kernel.org y linux-firmware son los canales automáticos. Los portales del fabricante sirven para contrastar IDs, BIOS y notas de compatibilidad; NOVA no ejecuta instaladores de Windows o scripts externos."
        ))
        for url, label in (
            ("https://packages.debian.org/", "Debian Packages"),
            ("https://www.kernel.org/", "Linux Kernel"),
            ("https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/", "Linux Firmware"),
        ):
            outer.append(Gtk.LinkButton.new_with_label(url, label))
        return self.scroll_page(outer)

    def build_performance_page(self):
        page = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        page.append(self.card(
            "Límites térmicos y de potencia",
            "NOVA controla límites Intel RAPL PL1/PL2 cuando el firmware y el kernel los exponen. No desactiva PROCHOT, no fuerza voltajes ni anula las protecciones térmicas del procesador."
        ))
        self.power_view = self.text_view()
        self.power_view.set_size_request(-1, 100)
        page.append(self.power_view)

        grid = Gtk.Grid(column_spacing=14, row_spacing=10)
        grid.attach(Gtk.Label(label="PL1 sostenido (W)", xalign=0), 0, 0, 1, 1)
        self.pl1_spin = Gtk.SpinButton.new_with_range(5, 45, 1)
        self.pl1_spin.set_value(18)
        grid.attach(self.pl1_spin, 1, 0, 1, 1)
        grid.attach(Gtk.Label(label="PL2 turbo (W)", xalign=0), 0, 1, 1, 1)
        self.pl2_spin = Gtk.SpinButton.new_with_range(10, 65, 1)
        self.pl2_spin.set_value(30)
        grid.attach(self.pl2_spin, 1, 1, 1, 1)
        page.append(grid)

        self.persist_check = Gtk.CheckButton(label="Guardar estos límites y aplicarlos en cada arranque")
        page.append(self.persist_check)
        apply_button = Gtk.Button(label="Aplicar límites CPU")
        apply_button.connect("clicked", self.apply_power_limits)
        page.append(apply_button)
        page.append(self.card(
            "Perfil inicial sugerido para i5-13420H",
            "18 W PL1 / 30 W PL2 es una base conservadora para probar en el VivoBook, no una garantía de 60 °C. La temperatura real depende de carga, ambiente, pasta térmica y ventilación. Ajusta gradualmente y mide."
        ))
        return self.scroll_page(page)

    def build_memory_page(self):
        page = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        page.append(self.card(
            "Gestión de memoria tipo ISLC, adaptada a Linux",
            "Linux no mantiene una Standby List idéntica a Windows. El kernel recupera caché automáticamente bajo presión. NOVA habilita ZRAM comprimida; el borrado manual de caché queda como herramienta de diagnóstico, nunca como tarea periódica."
        ))
        self.memory_view = self.text_view()
        page.append(self.memory_view)
        clean = Gtk.Button(label="Liberar caché de archivos (manual)")
        clean.connect("clicked", self.reclaim_cache)
        page.append(clean)
        page.append(self.card(
            "Importante",
            "Vaciar caché no crea RAM física libre y puede empeorar cargas de juegos o aplicaciones al obligarlas a leer de nuevo desde el SSD. No se ejecuta automáticamente."
        ))
        return self.scroll_page(page)

    def build_cooling_page(self):
        page = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        page.append(self.card(
            "Control de ventiladores",
            "NOVAOS lee RPM y temperaturas que el kernel exponga mediante hwmon. En portátiles ASUS el controlador integrado (EC) normalmente conserva el mando. Esta pestaña es de lectura; no fuerza PWM ni instala controladores de ventilador externos."
        ))
        self.cooling_view = self.text_view()
        page.append(self.cooling_view)
        refresh = Gtk.Button(label="Detectar ventiladores")
        refresh.connect("clicked", lambda _b: self.refresh_cooling())
        page.append(refresh)
        page.append(self.card(
            "Control térmico seguro",
            "NOVAOS no ofrece perfiles ni curvas de ventilador cuando el equipo no expone una interfaz PWM compatible y probada. En ese caso, el EC/BIOS conserva el control automático."
        ))
        return self.scroll_page(page)

    def build_firmware_page(self):
        page = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        page.append(self.card(
            "BIOS para ASUS VivoBook X1502VA",
            "Detecta el modelo exacto, compara la versión instalada con ASUS y solo descarga si puede validar enlace oficial y SHA-256. Nunca flashea BIOS automáticamente."
        ))
        bios_check = Gtk.Button(label="Comparar BIOS oficial X1502VA")
        bios_check.connect("clicked", lambda _b: subprocess.Popen(["foot", "-e", "/usr/libexec/novaos-asus-bios", "check"]))
        page.append(bios_check)
        bios_download = Gtk.Button(label="Descargar BIOS verificada si está desactualizada")
        bios_download.connect("clicked", lambda _b: subprocess.Popen(["foot", "-e", "/usr/libexec/novaos-asus-bios", "download"]))
        page.append(bios_download)
        bios_guide = Gtk.Button(label="Mostrar guía de instalación EZ Flash")
        bios_guide.connect("clicked", lambda _b: subprocess.Popen(["foot", "-e", "/usr/libexec/novaos-asus-bios", "guide"]))
        page.append(bios_guide)
        page.append(self.card(
            "BIOS / UEFI, TPM y firmware",
            "NOVA identifica BIOS/UEFI y firmware de placa, SSD y periféricos mediante fwupd/LVFS. Solo ofrecerá cápsulas firmadas y compatibles con el GUID/variante del equipo. Si el OEM no publica soporte LVFS, informa que no hay actualización automática; nunca fuerza una BIOS de otro modelo."
        ))
        check = Gtk.Button(label="Buscar BIOS/UEFI y firmware compatible")
        check.connect("clicked", lambda _b: self.run_async([["/usr/libexec/novaos-driver-manager", "firmware", "check"]], "Comprobación LVFS / fwupd"))
        page.append(check)
        install = Gtk.Button(label="Instalar actualizaciones ofrecidas por fwupd")
        install.connect("clicked", self.install_firmware)
        page.append(install)
        for url, label in (
            ("https://www.asus.com/support/Download-Center/", "ASUS Support"),
            ("https://support.hp.com/drivers", "HP Drivers"),
            ("https://pcsupport.lenovo.com/", "Lenovo Support"),
            ("https://www.dell.com/support/home/", "Dell Support"),
            ("https://www.acer.com/support", "Acer Support"),
            ("https://www.intel.com/content/www/us/en/download-center/home.html", "Intel Downloads"),
            ("https://www.amd.com/en/support/download/drivers.html", "AMD Drivers"),
            ("https://www.nvidia.com/Download/index.aspx", "NVIDIA Drivers"),
            ("https://fwupd.org/lvfs/devicelist", "LVFS Device List"),
        ):
            page.append(Gtk.LinkButton.new_with_label(url, label))
        return self.scroll_page(page)

    def log(self, message: str):
        if not self.log_buffer:
            return
        end = self.log_buffer.get_end_iter()
        self.log_buffer.insert(end, message.rstrip() + "\n\n")

    def run_async(self, commands: list[list[str]], title: str):
        self.log(f"== {title}")

        def worker():
            for command in commands:
                argv = command
                needs_admin = (
                    Path(command[0]).name == "novaos-hwctl"
                    or (
                        Path(command[0]).name == "novaos-driver-manager"
                        and command[1:2] == ["drivers-update"]
                    )
                )
                if needs_admin and os.geteuid() != 0 and shutil.which("pkexec"):
                    argv = ["pkexec", *command]
                elif needs_admin and os.geteuid() != 0 and shutil.which("sudo"):
                    argv = ["sudo", *command]
                try:
                    result = subprocess.run(argv, capture_output=True, text=True, timeout=1800, check=False)
                    output = (result.stdout or "") + (result.stderr or "")
                    if not output:
                        output = f"Código de salida: {result.returncode}\n"
                    GLib.idle_add(self.log, "$ " + " ".join(argv) + "\n" + output)
                    if result.returncode != 0:
                        GLib.idle_add(self.log, "Proceso detenido porque el comando anterior falló.")
                        break
                except (OSError, subprocess.TimeoutExpired) as exc:
                    GLib.idle_add(self.log, f"Error ejecutando {' '.join(argv)}: {exc}")
                    break
            GLib.idle_add(self.refresh_all)

        threading.Thread(target=worker, daemon=True).start()

    def update_drivers(self, _button):
        self.run_async([["/usr/libexec/novaos-driver-manager", "drivers-update"]], "Buscar y actualizar drivers, firmware, microcódigo, Mesa y kernel Debian firmado")

    def apply_power_limits(self, _button):
        pl1 = int(self.pl1_spin.get_value())
        pl2 = int(self.pl2_spin.get_value())
        if pl2 < pl1:
            self.log("Error: PL2 debe ser igual o superior a PL1.")
            return
        command = ["/usr/libexec/novaos-hwctl", "set-power-limits", str(pl1), str(pl2)]
        if self.persist_check.get_active():
            command.append("--persist")
        self.run_async([command], f"Aplicar PL1={pl1} W / PL2={pl2} W")

    def reclaim_cache(self, _button):
        self.run_async([["/usr/libexec/novaos-hwctl", "reclaim-cache"]], "Limpieza manual de caché de archivos")

    def install_firmware(self, _button):
        if not shutil.which("foot"):
            self.log("No se encontró foot. Abre una terminal y ejecuta: pkexec /usr/libexec/novaos-driver-manager firmware update")
            return
        try:
            subprocess.Popen(["foot", "-e", "pkexec", "/usr/libexec/novaos-driver-manager", "firmware", "update"])
            self.log("Se abrió la actualización interactiva de firmware. Mantén el cargador conectado y no apagues el equipo.")
        except OSError as exc:
            self.log(f"No se pudo abrir fwupd: {exc}")

    def refresh_hardware(self):
        text = hardware_report()
        self.hardware_view.get_buffer().set_text(text)
        self.log("Inventario de hardware actualizado.")

    def refresh_cooling(self):
        self.cooling_view.get_buffer().set_text(cooling_report())
        self.log("Detección de ventiladores actualizada.")

    def refresh_all(self):
        if not self.window:
            return
        if self.summary_label:
            self.summary_label.set_text(
                f"{dmi_value('product_name')}\nCPU: {cpu_model()}\nKernel: {platform.release()}\nArquitectura: {platform.machine()}\nTemperaturas:\n{temperatures()}"
            )
        if self.hardware_view:
            self.hardware_view.get_buffer().set_text(hardware_report())
        if self.power_view:
            self.power_view.get_buffer().set_text(power_report() + "\n\n" + temperatures())
        if self.memory_view:
            self.memory_view.get_buffer().set_text(memory_report())
        if self.cooling_view:
            self.cooling_view.get_buffer().set_text(cooling_report())


def main():
    app = HardwareCenter()
    return app.run(None)


if __name__ == "__main__":
    raise SystemExit(main())
