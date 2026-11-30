# Floatfin

A ready-to-use GNOME desktop built on [Universal Blue](https://universal-blue.org)'s
Silverblue main: gaming, retrogaming, productivity and everyday apps, Material
You colours generated from your wallpaper by matugen, and a GTK4 app to change
them.

The desktop is a normal GNOME session on an immutable Fedora base. Universal
Blue's base already carries the codecs, RPM Fusion, hardware acceleration,
controller rules and automatic updates. Floatfin adds the look, the apps and the
small tools that make the desktop feel finished on first boot — including on
older, low-memory hardware.

This is a personal project, not an official Fedora or Universal Blue image.

**[Read the user guide](docs.md)** for the desktop, the `floatfin` command,
the appearance app, updates and troubleshooting.

## The look

[Material GNOME](https://github.com/SakibShahariar/material-gnome-theme) provides
one palette for GTK3, GTK4/libadwaita and the GNOME Shell. Its icon partner,
Tela Circle, is installed and selected system-wide, so shell, legacy apps,
modern apps and the dock agree.

[matugen](https://github.com/InioX/matugen) generates that palette from a
wallpaper or a single colour and renders the theme's own templates. It is wired
into both `floatfin` and the **Floatfin Appearance** app: pick an image, get a
Material 3 desktop. Fourteen ready-made palettes ship with the theme for anyone
who would rather not generate one, and the shipped top-bar layouts (floating
capsule, pill, segmented, unified and others) are switchable.

The desktop, the lock screen and the login screen start on
`minimal-lake-vector-art.jpg`, a pale vector lake, because it is quiet behind
windows and gives matugen a soft palette. Keep it, or change it in **Settings →
Appearance** or with `floatfin wallpaper set` (or `floatfin wallpaper
next|random` for the shipped set); matugen then recolours from whatever you
pick. The grey dog is the mascot: it is in the launcher, the boot splash, the
login screen and the fastfetch card.

## What is in the image

| | |
| :--- | :--- |
| Desktop | GNOME on Wayland, GDM, User Themes, Dash to Dock, AppIndicator, Caffeine, Just Perfection, GSConnect |
| Look | Material GNOME theme, Tela Circle icons, Comic Relief and Comic Mono fonts, matugen, `floatfin-material` (GTK4) |
| Every day | Files, Console, Text Editor, Papers, Loupe, Calculator, Clocks, Weather, Maps, Disks, Firefox, Transmission |
| Productivity | LibreOffice, Thunderbird, GIMP, Inkscape, OBS Studio, Snapshot |
| Gaming | Steam, GameMode, Gamescope, MangoHud, Vulkan tools, Heroic, Lutris, Bottles, ProtonUp-Qt, GOverlay |
| Retrogaming | RetroArch with its core downloader |
| Low-end hardware | zram swap, earlyoom, power profiles, thermal daemon, performance mode |
| Immutable tools | Floatfin Control Centre (updates, rollback, firewall, Flatpaks, services, login-screen wallpaper, offline guide), Floatfin News, GNOME Tweaks, Extensions, Flatseal, Extension Manager, Warehouse, Refine, Mission Center, Cockpit |
| Terminal | fish as the login shell, Starship, fastfetch, eza, bat, ripgrep, fzf, zoxide, atuin, helix, btop |

## Channels

| Channel | Base | Image |
| :--- | :--- | :--- |
| `stable` | Universal Blue Silverblue main, Fedora 44 | `ghcr.io/arikcnovais/floatfin:stable` |
| `latest` | Universal Blue Silverblue main, newest tag | `ghcr.io/arikcnovais/floatfin:latest` |

Both channels have the same desktop. `stable` follows the stable Fedora release,
`latest` follows every successful build.

## Install

From an existing Fedora Atomic, bootc or Universal Blue system:

```bash
sudo bootc switch ghcr.io/arikcnovais/floatfin:stable
systemctl reboot
```

Use `latest` instead of `stable` for the newest build. Home directories are
untouched. To go back, run `sudo bootc rollback` or pick the previous
deployment in the boot menu.

Verify a published image:

```bash
cosign verify --key cosign.pub ghcr.io/arikcnovais/floatfin:stable
```

The **Build Live ISOs** workflow produces `floatfin-stable-live-amd64.iso` and
`floatfin-latest-live-amd64.iso`. Check the artifact with
`sha256sum -c *.iso-CHECKSUM`, then write it to a USB stick. The full
instructions are in [docs.md](docs.md#live-iso).

## Use it

```bash
floatfin wallpaper list         # the shipped set, and the default's name
floatfin wallpaper set <name>   # desktop and lock screen, any image path works
floatfin theme apply            # colours from the current wallpaper (matugen)
floatfin theme preset           # or one of the shipped palettes
floatfin theme layout           # change the top bar
floatfin appearance mode light  # light, dark, or follow the system
floatfin performance on         # animations off on older hardware
floatfin night on               # GNOME night light
floatfin doctor                 # check the theme, the shell and the extensions
floatfin-material               # the same things in a GTK4 window
floatfin centre                 # updates, firewall, Flatpaks, services, guide
floatfin news                   # what changed in this image
floatfin gdm apply              # use your wallpaper on the login screen
```

GNOME Tweaks, Extensions, Flatseal and Mission Center are installed for
everything else. `floatfin help` lists every command, and
`/usr/share/floatfin/keybinds.txt` lists the shortcuts.

## Build

```bash
./build-image.sh recipes/floatfin-stable.yml
```

The default recipe is `recipes/floatfin-stable.yml`. `build-image.sh` uses
Podman and the BlueBuild CLI. Set `BUILD_DRIVER=docker` to use Docker instead.
Both recipes include `recipes/features/floatfin.yml`.

The theme and icon theme are pinned by commit in
`files/scripts/install-material-theme.sh`; matugen is fetched from its release
in `files/scripts/install-matugen.sh`. Both run at build time, so an installed
system never needs a first-boot download for its look.

## Notes

- Fedora packages are not patched. Configuration is layered into `/etc` and the
  theme into `/usr/share`, so a Fedora or Universal Blue update can improve the
  base without wiping the setup.
- The theme is copied to `~/.themes` on first login. Colours are then per user,
  changeable without root, and a `floatfin theme update` refreshes the copy
  after an image update.
- Flatpak apps get read-only access to the GTK config and theme directories on
  first login, which is the theme's recommended way to reach the sandbox. There
  is deliberately no `GTK_THEME` override.
- `libdvdcss` is not shipped, so encrypted DVDs are not supported.
- The shell stylesheet reloads at login. GTK apps change colours immediately.

## Credits

Floatfin depends on the Fedora Project, Universal Blue, GNOME and the BlueBuild
project. The Material theme is
[SakibShahariar's material-gnome-theme](https://github.com/SakibShahariar/material-gnome-theme)
(GPL-3.0), the icons are [Tela Circle](https://github.com/vinceliuice/Tela-circle-icon-theme),
and the colour engine is [matugen](https://github.com/InioX/matugen). The live
ISO build follows the titanoboa and Universal Blue installer approach.

The Floatfin dog is the project's mascot. Wallpapers come from Pexels and
Wallhaven, plus the shipped vector lake.

Floatfin is an unofficial personal project and is not affiliated with the
Fedora Project or Universal Blue.
