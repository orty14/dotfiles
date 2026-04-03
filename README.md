# orty's dotfiles
### Artix Linux · dinit · Hyprland

> The first public Hyprland dotfiles built specifically for **Artix Linux with dinit**.

![Artix](https://img.shields.io/badge/Artix-Linux-blue?style=flat-square&logo=artixlinux)
![Hyprland](https://img.shields.io/badge/WM-Hyprland-cyan?style=flat-square)
![Init](https://img.shields.io/badge/Init-dinit-orange?style=flat-square)
![Shell](https://img.shields.io/badge/Shell-fish-green?style=flat-square)

---

## Stack

| Role              | Tool                        |
|-------------------|-----------------------------|
| Window Manager    | Hyprland                    |
| Init System       | dinit (Artix Linux)         |
| Terminal          | kitty                       |
| Shell             | fish                        |
| Status Bar        | waybar                      |
| Launcher          | wofi                        |
| Wallpaper Daemon  | swww                        |
| Wallpaper Manager | waypaper                    |
| Color Scheme      | pywal (wal)                 |
| File Manager      | dolphin                     |
| Browser           | firefox                     |
| Font              | JetBrainsMono Nerd Font     |
| Audio             | pipewire + wireplumber      |

---

## Installation

> Tested on a fresh Artix Linux install with dinit.

```bash
git clone https://github.com/orty/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

The script will prompt you before each step:

- ▶ Install packages (pacman + yay)
- ▶ Set up config directory structure
- ▶ Symlink config files
- ▶ Set up & enable dinit user services

---

## Repo Structure

```
dotfiles/
├── install.sh                  ← main installer
├── .config/
│   ├── hypr/
│   │   └── hyprland.conf
│   ├── kitty/
│   │   └── kitty.conf
│   ├── waybar/
│   │   ├── config.jsonc
│   │   └── style.css
│   ├── wofi/
│   │   └── style.css
│   └── waypaper/
│       └── config.ini
└── scripts/
    └── power.sh                ← wofi power menu
```

---

## dinit Notes

This is built for **Artix Linux with dinit** — not systemd.

Audio (pipewire + wireplumber) is managed as **dinit user services** under `~/.config/dinit.d/`. The installer writes these service files and enables them automatically if your user dinit session is running.

To start audio manually after install:

```bash
dinitctl --user start pipewire
dinitctl --user start wireplumber
```

To enable them to start on login:

```bash
dinitctl --user enable pipewire
dinitctl --user enable wireplumber
```

---

## Keybindings

| Shortcut              | Action                |
|-----------------------|-----------------------|
| `SUPER + RETURN`      | Open kitty            |
| `SUPER + SPACE`       | wofi launcher         |
| `SUPER + M`           | Power menu            |
| `SUPER + B`           | Firefox               |
| `SUPER + E`           | Dolphin               |
| `SUPER + Q`           | Close window          |
| `SUPER + V`           | Toggle float          |
| `SUPER + 1–9`         | Switch workspaces     |
| `SUPER + SHIFT + 1–9` | Move window to ws     |
| `SUPER + arrows`      | Move focus            |

---

## After Installing

1. Drop wallpapers into `~/Pictures/Wallpapers/`
2. Open `waypaper` to select a wallpaper — this also generates pywal colours for kitty, waybar, and wofi
3. Log into Hyprland

---

## Credits

Built by **orty** on Artix Linux.
