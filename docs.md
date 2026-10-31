# Floatfin user guide

Floatfin is a Fedora Sway Atomic image with the desktop already set up. Fedora's
Sway session, Waybar, rofi and keybindings are still there. Floatfin adds a dock,
an application drawer, notifications, clipboard history, screenshots, a lock
screen, GTK applications, codecs, a Deepin theme and icon set, light and dark
mode, and fish as the login shell.

This guide covers installation, the desktop, the `floatfin` command, updates and
common problems. It is written for the person using the machine, not for the
build system.

## Contents

- [Install](#install)
- [First login](#first-login)
- [The desktop](#the-desktop)
- [Keybindings](#keybindings)
- [The floatfin command](#the-floatfin-command)
- [Applications](#applications)
- [Updates and rollback](#updates-and-rollback)
- [Home, Flatpaks and Homebrew](#home-flatpaks-and-homebrew)
- [Troubleshooting](#troubleshooting)
- [Building the image](#building-the-image)
- [Project layout](#project-layout)
- [Credits](#credits)

## Install

### From Fedora Atomic or bootc

```bash
sudo bootc switch ghcr.io/arikcnovais/floatfin:stable
systemctl reboot
```

Replace `stable` with `latest` for the newest build. Both channels have the same
desktop. `stable` is the release channel; `latest` follows every successful
build.

Your home directory is not touched. The previous deployment stays in the boot
menu, so you can pick it there if something goes wrong.

To verify a published image:

```bash
cosign verify --key cosign.pub ghcr.io/arikcnovais/floatfin:stable
```

On an older rpm-ostree system, use `sudo rpm-ostree rebase` with the same image
reference instead of `bootc switch`.

### Live ISO

Download the ISO artifact from the latest successful **Build Live ISOs** run.
The two files are:

- `floatfin-stable-live-amd64.iso`
- `floatfin-latest-live-amd64.iso`

Check it with `sha256sum -c *.iso-CHECKSUM`, then write it to a USB stick with
Ventoy, Rufus or balenaEtcher. Boot the stick and choose **Launch Floatfin
Installer**. To try the desktop without touching a disk, boot it in a virtual
machine.

To build an ISO locally from a published image:

```bash
./download-iso.sh stable
```

### Apply to an existing Fedora Sway

`apply-to-fedora-sway.sh` gives a normal dnf-based Fedora Sway install the same
packages and configuration:

```bash
sudo ./apply-to-fedora-sway.sh            # packages, files and post-install
sudo ./apply-to-fedora-sway.sh packages   # packages only
sudo ./apply-to-fedora-sway.sh files      # configuration only
sudo ./apply-to-fedora-sway.sh post       # services, shells, caches, checks
```

Replaced files are backed up to `/var/backups/floatfin-<timestamp>/`, and the
script logs to `/var/log/floatfin-apply.log`. Branding, Homebrew and the
first-boot Flatpaks are left out. RPM Fusion is enabled if it is missing.

## First login

The session starts Sway, the top Waybar, the dock on the bottom edge and the
SwayNotificationCenter daemon. There is no setup wizard.

Fish is the login shell. Existing accounts are switched on first boot by
`floatfin-set-shell.service`. New accounts get fish from `/etc/default/useradd`.

If you want to keep another shell, create the opt-out file before the first
boot, or switch back afterwards:

```bash
mkdir -p ~/.config/floatfin
touch ~/.config/floatfin/keep-shell
chsh -s /usr/bin/bash
```

The shell layer is shared by bash, zsh and fish. All three get Starship,
zoxide, fzf, atuin, eza, bat and the same shortcuts. The `~` login card appears
once per login; `~/.config/floatfin/no-greeting` turns it off, and
`~/.config/floatfin/no-aliases` disables the aliases.

The first boot also copies Homebrew into `/home/linuxbrew` and installs the
GOverlay and ProtonUp-Qt Flatpaks. These are one-time steps, not something you
need to run.

## The desktop

- **Top bar:** Fedora's Waybar layout with launcher, notifications, caffeine,
  power profile, disk, keyboard layout, settings and power.
- **Dock:** a second Waybar instance along the bottom edge. It has the launcher
  and workspaces on the left, the taskbar in the middle, and the tray, clock,
  trash count and power actions on the right.
- **Drawer:** nwg-drawer shows the application grid.
- **Launcher:** rofi, themed to match Waybar. wofi is the fallback.
- **Notifications:** SwayNotificationCenter. Use **Super + n** to open it.
- **Clipboard:** cliphist stores text and images. Use **Super + Shift + v**.
- **Lock and idle:** swaylock locks the session after five minutes and blanks
  the screen after ten. **Super + Escape** locks immediately.
- **Power menu:** wlogout on **Super + p**, and the power buttons in the bar and
  dock.

The dock, the drawer, notifications, file dialogs and GTK applications follow
the GTK theme and icon theme. The top Waybar keeps Fedora's palette.

### Light and dark mode

The settings menu has light, dark and toggle entries. From a terminal:

```bash
floatfin appearance mode dark
floatfin appearance mode light
floatfin appearance mode toggle
```

Switching mode picks the light or dark variant of the current GTK theme and
icon theme when one exists. The Deepin themes and Bloom icons are the default,
with adw-gtk3 and Papirus as fallbacks.

### GTK and icon themes

```bash
floatfin appearance theme list
floatfin appearance theme set deepin-dark
floatfin appearance theme choose
floatfin appearance icons list
floatfin appearance icons set bloom-dark
floatfin appearance icons choose
floatfin appearance show
floatfin appearance reset
```

`floatfin appearance reset` removes the saved choice and returns to the system
defaults. The choice is stored in `~/.config/floatfin/appearance.conf`, applied
with `gsettings`, and written to `~/.config/gtk-3.0/settings.ini` and
`~/.config/gtk-4.0/settings.ini`.

## Keybindings

Super is the Windows or Command key. Mod means Super below.

Fedora's own bindings keep their meaning. Floatfin only adds keys Fedora leaves
free. Two Fedora bindings are worth remembering:

- **Mod + e** is "layout toggle split", not the file manager.
- **Mod + v** is "split vertically", not clipboard history.

The file manager is on **Mod + Shift + f**, and clipboard history is on
**Mod + Shift + v**.

| Keys | Action |
| :--- | :--- |
| Mod + Return | Terminal (foot) |
| Mod + d | Application launcher |
| Mod + Shift + d | Application grid |
| Mod + Shift + f | Files (Nemo) |
| Mod + Shift + b | Browser (Firefox) |
| Mod + t | Text editor (Pluma) |
| Mod + n | Notification centre |
| Mod + Shift + v | Clipboard history |
| Mod + p | Power menu |
| Mod + h, j, k, l | Focus left, down, up, right |
| Mod + Shift + h, j, k, l | Move window |
| Mod + b, v | Split horizontally, vertically |
| Mod + e, s, w | Toggle split, stacking, tabbed |
| Mod + f | Fullscreen |
| Mod + Shift + Space | Toggle floating |
| Mod + r | Resize mode; arrows resize, Escape leaves |
| Mod + q | Close window |
| Mod + 1 to 0 | Switch workspace |
| Mod + Shift + 1 to 0 | Move window to workspace |
| Mod + Tab | Previous workspace |
| Mod + minus | Show scratchpad |
| Mod + Shift + minus | Move window to scratchpad |
| Mod + Shift + g | Remove gaps |
| Mod + Ctrl + g | Restore gaps |
| Print | Save the active output |
| Alt + Print | Save the active window |
| Ctrl + Print | Select an area and save it |
| Mod + Shift + s | Select an area and copy it |
| Mod + Shift + m | Settings menu |
| Mod + Escape | Lock the screen |
| Mod + Shift + c | Reload the Sway configuration |
| Mod + Shift + r | Restart Sway in place |
| Mod + x | Exit Floatfin |
| Mod + Shift + w | Show or hide the status bar |
| Mod + Shift + / | Show the cheat sheet |

The full list is at `/usr/share/floatfin/keybinds.txt`. Volume, microphone,
brightness and player keys use Fedora's Sway defaults.

## The floatfin command

`floatfin` handles settings that belong to the user. It is not a package
manager and it does not switch shells.

```bash
floatfin wallpaper list|current|set|next|random|pick|pictures|desktop|default|restore
floatfin keyboard show|list|set|toggle|swap|options|reset
floatfin night show|on|off|toggle|set|warmer|cooler|schedule|reset
floatfin appearance show|mode|theme|icons|reset
floatfin sway show|layout|gaps|borders|toggle|bar|dock|doctor|reset|menu
floatfin tweaks
```

Run `floatfin help` or `floatfin <command> help` for the full list.

### Wallpapers

```bash
floatfin wallpaper list
floatfin wallpaper set pexels-costa-18483100.jpg
floatfin wallpaper next
floatfin wallpaper random
floatfin wallpaper pick
floatfin wallpaper pictures
floatfin wallpaper desktop
floatfin wallpaper default
```

There are 47 wallpapers in `/usr/share/backgrounds/floatfin/`. `set` accepts a
name from that folder or any image path. `pick` chooses a folder and then an
image inside it. The choice is reapplied on login.

### Keyboard

```bash
floatfin keyboard show
floatfin keyboard list
floatfin keyboard set abnt2
floatfin keyboard set us-intl --also abnt2
floatfin keyboard toggle
floatfin keyboard swap
floatfin keyboard options grp:alt_shift_toggle
floatfin keyboard reset
```

`--also <layout>` adds a second layout and a toggle key. Add `--system` to change
the console and the login screen too. `reset` removes the override and lets the
system layout apply again.

### Night light

```bash
floatfin night on
floatfin night set 3500
floatfin night warmer
floatfin night cooler
floatfin night schedule -23.55 -46.63
floatfin night schedule off
floatfin night show
floatfin night reset
```

Night light uses gammastep. A temperature between 1000K and 6500K is allowed;
6500K is neutral. With a position, the temperature follows the sun. Without
one, the chosen temperature stays fixed.

### Sway settings

```bash
floatfin sway show
floatfin sway layout tile
floatfin sway gaps compact
floatfin sway borders thin
floatfin sway smart-gaps toggle
floatfin sway smart-borders toggle
floatfin sway focus-follows-mouse toggle
floatfin sway bar top
floatfin sway bar bottom
floatfin sway bar show
floatfin sway bar hide
floatfin sway dock toggle
floatfin sway dock restart
floatfin sway dock status
floatfin sway doctor
floatfin sway reset
```

Layouts apply to the focused container, because Sway has no session-wide layout.
Gaps presets are `off`, `compact`, `default` and `roomy`. Borders are `none`,
`thin` and `normal`.

### The settings menu

`floatfin tweaks`, `floatfin sway menu` and **Super + Shift + m** open the same
menu. It covers wallpaper, light and dark mode, GTK and icon themes, layout,
gaps, borders, keyboard, night light, bar, dock and the configuration check.

The menu and the command line call the same code, so a setting made in one is
visible in the other.

### Where settings live

| Path | Contents |
| :--- | :--- |
| `~/.config/floatfin/wallpaper` | Saved wallpaper |
| `~/.config/floatfin/keyboard.conf` | Keyboard layout and options |
| `~/.config/floatfin/appearance.conf` | Mode, GTK theme, icon theme |
| `~/.config/floatfin/night.conf` | Night light settings |
| `~/.config/floatfin/sway.conf` | Gaps, borders, bar and dock |
| `~/.config/sway/config.d/` | Sway drop-ins written by `floatfin` |
| `~/.config/gtk-3.0/settings.ini` | User GTK 3 settings |
| `~/.config/gtk-4.0/settings.ini` | User GTK 4 settings |

The system defaults are in `/etc/floatfin/` and `/etc/sway/config.d/`.

## Applications

The image includes:

- **Files and documents:** Nemo, Pluma, Engrampa, Atril, Eye of MATE,
  Galculator, GParted, GNOME Disk Utility, Simple Scan, Seahorse, LXAppearance.
- **Media:** Celluloid, Transmission GTK, MPV and GStreamer codecs from RPM
  Fusion, with VA-API decode.
- **System:** Cockpit, GNOME Keyring, NetworkManager connection editor,
  Blueman, Pavucontrol, PolicyKit.
- **Containers and virtual machines:** Podman, Buildah, Skopeo, Distrobox,
  libvirt and virt-manager.
- **Gaming:** Steam, GameMode, Gamescope, MangoHud, plus GOverlay and
  ProtonUp-Qt as Flatpaks.
- **Development:** git, helix, uv, ruff, just, hyperfine, tokei and the usual
  build tools.
- **Terminal:** foot with the Floatfin theme, fish as the login shell, Starship,
  zoxide, fzf, atuin, eza, bat, ripgrep, fd, btop and fastfetch.

## Updates and rollback

On a bootc system:

```bash
sudo bootc upgrade
sudo bootc status
systemctl reboot
```

On an older rpm-ostree system:

```bash
sudo rpm-ostree upgrade
sudo rpm-ostree status
systemctl reboot
```

Automatic image updates and Flatpak updates are enabled. Your home directory,
`/etc` changes and user configuration are kept. If an update causes a problem,
roll back:

```bash
sudo bootc rollback
systemctl reboot
```

or choose the previous deployment in the boot menu. The same works with
`sudo rpm-ostree rollback`.

To move between channels, switch the image reference:

```bash
sudo bootc switch ghcr.io/arikcnovais/floatfin:latest
systemctl reboot
```

## Home, Flatpaks and Homebrew

Your home directory is never part of the image. Files there survive updates and
rollbacks.

Flatpaks are installed system-wide on first boot and updated automatically.
List them with `flatpak list`. Install more from Flathub with
`flatpak install flathub <app-id>`.

Homebrew lives in `/home/linuxbrew` and is on `PATH` for interactive shells.
The preinstalled command line tools can be restored with:

```bash
brew bundle --file /usr/share/floatfin/homebrew/floatfin-cli.Brewfile
```

Homebrew is not available to root.

## Troubleshooting

Start with the built-in check:

```bash
floatfin sway doctor
```

It checks the Sway session, Waybar, SwayNotificationCenter, the dock, the
configuration files and every keybinding target.

### The bar or dock is missing

```bash
floatfin sway bar show
floatfin sway dock status
floatfin sway dock restart
```

If Waybar itself crashed, reload the session with **Mod + Shift + c** or start
it again from a terminal with `waybar`.

### The theme did not change

```bash
floatfin appearance show
```

Check that the theme exists in `floatfin appearance theme list`. If
`gsettings` printed nothing, the change is still saved and applies at the next
login. `floatfin appearance reset` returns to the system defaults.

### Night light is not working

```bash
floatfin night show
```

Night light needs a Wayland session and gammastep. Make sure it is turned on with
`floatfin night on`, then check the log at
`~/.cache/floatfin/gammastep.log`.

### The dock does not appear

Check its log:

```bash
less ~/.cache/floatfin/dock.log
```

Then restart it with `floatfin sway dock restart`.

### Reset a setting

Every command has a reset:

```bash
floatfin appearance reset
floatfin keyboard reset
floatfin night reset
floatfin sway reset
```

Wallpaper can be returned to the default with `floatfin wallpaper default`.

### Logs

- Sway and session services: `journalctl --user -b`
- System services: `journalctl -b`
- Dock: `~/.cache/floatfin/dock.log`
- Night light: `~/.cache/floatfin/gammastep.log`
- Apply script: `/var/log/floatfin-apply.log`

## Building the image

```bash
./build-image.sh recipes/floatfin-stable.yml
```

The default recipe is `recipes/floatfin-stable.yml`. `build-image.sh` uses
Podman and the BlueBuild CLI. Set `BUILD_DRIVER=docker` to use Docker instead.

The recipes are:

- `recipes/floatfin-stable.yml`: Fedora 44, `stable`
- `recipes/floatfin-latest.yml`: Fedora 44, `latest`

Both include `recipes/features/floatfin.yml`. Features are split by concern:
Sway, desktop apps, codecs, fonts, terminal, devops, integration,
virtualization, gaming, Universal Blue extras, Homebrew, Cockpit, system files
and overrides.

## Project layout

```text
recipes/                  BlueBuild recipes, one per channel
recipes/features/         Shared feature modules
files/scripts/            Build-time scripts
files/system/             Files copied into the image
  etc/sway/config.d/      Sway drop-ins
  etc/xdg/waybar/         Top bar
  etc/xdg/waybar-dock/    Dock
  etc/profile.d/          Shell environment and aliases
  usr/bin/floatfin        The floatfin command
  usr/libexec/floatfin/   Dock, drawer, menu and helper scripts
  usr/share/backgrounds/  Wallpapers
branding/                 Logo source
installer/                Live ISO build and Anaconda hooks
website/                  Static project page
```

## Credits

Floatfin depends on the Fedora Project, the Fedora Sway SIG, Sway and wlroots,
nwg-piotr's nwg-shell tools, Alexays' Waybar and the BlueBuild project. The live
ISO build follows the titanoboa and Universal Blue installer approach.

The logo is Tux, drawn by Larry Ewing for the Linux kernel, wearing a hat.
Wallpapers come from Pexels and Wallhaven.

Floatfin is an unofficial personal project and is not affiliated with the Fedora
Project.
