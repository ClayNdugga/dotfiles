#!/usr/bin/env python3
"""Brightness / color-temperature popup for Waybar.

Click the brightness pill to open; click it again (or press Esc, or click
another window) to close. Has sliders for screen brightness, temperature and
gamma, plus three hyprsunset presets: Off, Sunset (your schedule) and Dark.
"""
import os
import subprocess
import sys

# gtk-layer-shell must be loaded before libwayland-client, so re-exec with it preloaded.
_LIB = "/usr/lib/libgtk-layer-shell.so"
if _LIB not in os.environ.get("LD_PRELOAD", "") and os.path.exists(_LIB):
    os.environ["LD_PRELOAD"] = (_LIB + ":" + os.environ.get("LD_PRELOAD", "")).rstrip(":")
    os.execv(sys.executable, [sys.executable, *sys.argv])

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, GLib, Gtk, GtkLayerShell  # noqa: E402

NIGHTLIGHT = os.path.expanduser("~/.config/waybar/scripts/nightlight.sh")
PIDFILE = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "brightness-popup.pid")

CSS = b"""
window { background: transparent; }
.panel {
  background: rgba(14, 18, 26, 0.92);
  border: 1px solid rgba(255, 255, 255, 0.10);
  border-radius: 18px;
  padding: 14px 16px;
  color: #e6e6e6;
  font-family: "JetBrainsMono Nerd Font";
  font-size: 13px;
}
.row-label { color: #8b95a7; min-width: 92px; }
.value { color: #9fcdf5; min-width: 56px; }
scale trough { background: rgba(255,255,255,0.12); min-height: 4px; border-radius: 4px; }
scale highlight { background: #3d8fe8; border-radius: 4px; }
scale slider { background: #e6e6e6; min-width: 14px; min-height: 14px; border-radius: 14px; margin: -6px; }
button.preset {
  background: rgba(255,255,255,0.06); color: #e6e6e6;
  border: 1px solid rgba(255,255,255,0.10); border-radius: 100px; padding: 4px 14px;
}
button.preset:hover { background: rgba(255,255,255,0.14); }
button.preset.active { background: #3d8fe8; color: #0e1320; border-color: #3d8fe8; }
"""


def run(*cmd, capture=False):
    if capture:
        return subprocess.run(cmd, capture_output=True, text=True).stdout.strip()
    subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def read_brightness():
    out = run("brightnessctl", "-m", capture=True)
    try:
        return int(out.split(",")[3].rstrip("%"))
    except (IndexError, ValueError):
        return 50


def read_sunset():
    """Current (temperature K, gamma %) from the running hyprsunset, else neutral."""
    t = run("hyprctl", "hyprsunset", "temperature", capture=True)
    g = run("hyprctl", "hyprsunset", "gamma", capture=True)
    try:
        return int(t), int(g)
    except ValueError:
        return 6000, 100


class Popup(Gtk.Window):
    def __init__(self):
        super().__init__()
        self.pending = {}

        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.TOP)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.TOP, True)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.LEFT, True)
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.TOP, 54)
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.LEFT, 60)
        GtkLayerShell.set_keyboard_mode(self, GtkLayerShell.KeyboardMode.ON_DEMAND)

        self.set_app_paintable(True)
        self.set_visual(self.get_screen().get_rgba_visual())

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        box.get_style_context().add_class("panel")
        self.add(box)

        temp, gamma = read_sunset()
        self.bright = self.add_slider(box, "Brightness", 1, 100, read_brightness(), "%", "b")
        self.temp = self.add_slider(box, "Temperature", 1000, 6500, min(temp, 6500), "K", "t")
        self.gamma = self.add_slider(box, "Gamma", 40, 100, max(min(gamma, 100), 40), "%", "g")

        presets = Gtk.Box(spacing=8, homogeneous=True)
        presets.set_margin_top(4)
        self.buttons = {}
        for key, label in (("off", "󰖙  Off"), ("sunset", "󰖔  Sunset"), ("dark", "󰽥  Dark")):
            b = Gtk.Button(label=label)
            b.get_style_context().add_class("preset")
            b.connect("clicked", self.on_preset, key)
            presets.pack_start(b, True, True, 0)
            self.buttons[key] = b
        box.pack_start(presets, False, False, 0)
        self.mark_preset()

        self.connect("key-press-event", lambda w, e: self.quit() if e.keyval == 65307 else None)
        self.connect("focus-out-event", lambda *a: GLib.timeout_add(150, self.quit))
        self.connect("destroy", lambda *a: Gtk.main_quit())
        self.show_all()

    def add_slider(self, box, name, lo, hi, val, unit, key):
        row = Gtk.Box(spacing=10)
        lab = Gtk.Label(label=name, xalign=0)
        lab.get_style_context().add_class("row-label")
        scale = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, lo, hi, 1)
        scale.set_value(val)
        scale.set_draw_value(False)
        scale.set_size_request(220, -1)
        value = Gtk.Label(label=f"{val}{unit}", xalign=1)
        value.get_style_context().add_class("value")
        scale.connect("value-changed", self.on_slider, key, value, unit)
        row.pack_start(lab, False, False, 0)
        row.pack_start(scale, True, True, 0)
        row.pack_start(value, False, False, 0)
        box.pack_start(row, False, False, 0)
        return scale

    def on_slider(self, scale, key, value_label, unit):
        value_label.set_text(f"{int(scale.get_value())}{unit}")
        # Debounce: apply 60ms after the last movement
        if key in self.pending:
            GLib.source_remove(self.pending[key])
        self.pending[key] = GLib.timeout_add(60, self.apply, key)

    def apply(self, key):
        self.pending.pop(key, None)
        if key == "b":
            run("brightnessctl", "set", f"{int(self.bright.get_value())}%")
            GLib.timeout_add(200, lambda: run("pkill", "-RTMIN+9", "waybar"))
        else:
            run(NIGHTLIGHT, "set", str(int(self.temp.get_value())), str(int(self.gamma.get_value())))
            GLib.timeout_add(300, self.mark_preset)
        return False

    def on_preset(self, _btn, key):
        run(NIGHTLIGHT, key)
        if key == "dark":
            self.temp.set_value(2000)
            self.gamma.set_value(40)
        elif key == "off":
            self.temp.set_value(6500)
            self.gamma.set_value(100)
        GLib.timeout_add(800, self.mark_preset)
        if key == "sunset":
            GLib.timeout_add(1200, self.sync_from_daemon)

    def sync_from_daemon(self):
        t, g = read_sunset()
        self.temp.set_value(min(t, 6500))
        self.gamma.set_value(max(min(g, 100), 40))
        return False

    def mark_preset(self):
        active = run(NIGHTLIGHT, "status", capture=True)
        for key, b in self.buttons.items():
            ctx = b.get_style_context()
            (ctx.add_class if key == active else ctx.remove_class)("active")
        return False

    def quit(self):
        self.destroy()
        return False


def main():
    # Toggle: a second invocation closes the running popup.
    if os.path.exists(PIDFILE):
        try:
            pid = int(open(PIDFILE).read())
            os.kill(pid, 15)
            os.remove(PIDFILE)
            return
        except (ValueError, OSError):
            pass
    open(PIDFILE, "w").write(str(os.getpid()))

    prov = Gtk.CssProvider()
    prov.load_from_data(CSS)
    Gtk.StyleContext.add_provider_for_screen(
        Gdk.Screen.get_default(), prov, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)
    Popup()
    try:
        Gtk.main()
    finally:
        try:
            os.remove(PIDFILE)
        except OSError:
            pass


if __name__ == "__main__":
    sys.exit(main())
