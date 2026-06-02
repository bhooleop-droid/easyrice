# 🌌 EasyRice

EasyRice is a distro-agnostic, optimized, from-scratch reimplementation of the `caelestia-dots` desktop shell built with Quickshell (Qt6/QML) and C++.

It fixes common installation hurdles of the original by removing `fish` script requirements, automating QML C++ plugin compilation, utilizing `windowrulev2` only, parameterizing design tokens, and enabling dynamic dynamic Material You generation.

---

## 🛠️ Requirements

- **Shell Engine:** `quickshell` (builds on Qt6)
- **Window Manager:** `hyprland`
- **Fonts:** `Outfit`, `CaskaydiaCove Nerd Font` (or any Nerd Font)
- **Utilities:** `foot` (terminal), `starship` (prompt), `brightnessctl` (brightness), `playerctl` (media)
- **Theming:** `python3` with `pillow` (for dynamic palette extraction)

---

## 🚀 One-Command Install

To set up EasyRice on your system:

```bash
./install.sh
```

To see what it does without modifying any files (dry run):

```bash
./install.sh --dry-run
```

---

## 🎹 Keybindings (Hyprland)

- **Super + Space:** Open/Close Application & Wallpaper Launcher
- **Super + M:** Open/Close Media & System Dashboard
- **Super + N:** Open/Close Notification History Center
- **Super + Return:** Launch Foot Terminal
- **Super + Q:** Close Focused Window

---

## 🎛️ IPC Commands

Incoming commands are handled over a UNIX socket. You can control the drawers externally using simple Python one-liners (distro-independent):

### Toggle Launcher
```bash
python3 -c "import socket, os; s=socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); s.connect(os.path.expanduser('~/.config/easyrice/ipc.sock')); s.send(b'toggle launcher')"
```

### Toggle Dashboard
```bash
python3 -c "import socket, os; s=socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); s.connect(os.path.expanduser('~/.config/easyrice/ipc.sock')); s.send(b'toggle dashboard')"
```

### Set Wallpaper (Triggers Theme Update)
```bash
python3 -c "import socket, os; s=socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); s.connect(os.path.expanduser('~/.config/easyrice/ipc.sock')); s.send(b'wallpaper set /path/to/image.png')"
```

---

## 🎨 File Structure

```
easyrice/
├── install.sh                  # Universal bash installer
├── uninstall.sh                # Clean removal script
├── shell/
│   ├── shell.qml               # Root entry point
│   ├── bar/                    # Status bar components
│   ├── launcher/               # App & wallpaper launcher
│   ├── notifications/          # Popup notification server
│   ├── dashboard/              # MPRIS & system level dashboard
│   ├── animations/             # High performance animation curves
│   └── services/               # IPC, Audio, and Hyprland tracking services
├── tokens/
│   └── default-tokens.json     # Global layout and style design tokens
└── themes/
    └── dynamic.py              # Wallpaper k-means theme generator
```
