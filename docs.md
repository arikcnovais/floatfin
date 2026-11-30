# Floatfin user guide

Floatfin is an immutable Fedora GNOME desktop built with
[BlueBuild](https://blue-build.org) on
[Universal Blue](https://universal-blue.org)'s Silverblue main. The desktop
comes set up: Material You colours from your wallpaper, the apps a normal day
needs, a gaming and retrogaming stack, and small tools for a system you cannot
edit by hand.

This is a personal project, not an official Fedora or Universal Blue image.

## Contents

- [Install](#install)
- [First login](#first-login)
- [The desktop](#the-desktop)
- [Colours and theming](#colours-and-theming)
- [The Floatfin Appearance app](#the-floatfin-appearance-app)
- [The Control Centre, news and the offline guide](#the-control-centre-news-and-the-offline-guide)
- [The floatfin command](#the-floatfin-command)
- [Applications](#applications)
- [Gaming and retrogaming](#gaming-and-retrogaming)
- [Older and low-memory hardware](#older-and-low-memory-hardware)
- [Updates and rollback](#updates-and-rollback)
- [Home, Flatpaks and Homebrew](#home-flatpaks-and-homebrew)
- [Troubleshooting](#troubleshooting)
- [Building the image](#building-the-image)
- [Project layout](#project-layout)
- [Credits](#credits)

## Install

### From Fedora Atomic, bootc or Universal Blue

```bash
sudo bootc switch ghcr.io/arikcnovais/floatfin:stable
systemctl reboot
```

`latest` is the other channel; it follows every successful build. Your home
directory is not touched. The previous deployment stays in the boot menu.

If you are on a non-bootc rpm-ostree system (an older Fedora Silverblue):

```bash
sudo rpm-ostree rebase ostree-image-signed:docker://ghcr.io/arikcnovais/floatfin:stable
systemctl reboot
```

### Live ISO

Download `floatfin-stable-live-amd64.iso` from the **Build Live ISOs** workflow
artifact, verify it, and write it to a USB stick:

```bash
sha256sum -c floatfin-stable-live-amd64.iso-CHECKSUM
sudo dd if=floatfin-stable-live-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

The live session is a normal GNOME desktop with Anaconda. Install with the
installer and reboot into the installed system.

### On an existing Fedora GNOME

You do not need the image to try the look. On Fedora Workstation or Silverblue,
run the helper in this repository; it installs the theme, icons, matugen and the
`floatfin` tools for the current user:

```bash
./apply-to-fedora-gnome.sh
```

It does not install packages, change repositories or rebuild the image.

## First login

Everything is already in place; three things happen once, per user, so that the
look belongs to the account rather than the read-only image:

1. The Material theme is copied to `~/.themes/Material-Gnome`, and the GTK4
   stylesheets are linked into `~/.config/gtk-4.0`.
2. The User Themes extension is pointed at the theme, and the desktop
   extensions (Dash to Dock, AppIndicator, Caffeine, Just Perfection) are
   enabled.
3. Flatpak apps are granted read-only access to the GTK config and theme
   directories, so they follow the same theme instead of falling back to
   Adwaita.

The system ones run as `floatfin-theme-setup.service` in your user session and
write `~/.config/floatfin/theme-setup.done` when done. Re-run by hand with
`/usr/libexec/floatfin/theme-setup --force`.

The shell stylsheet is loaded at login. If the panel does not look Material on
the very first boot, log out and back in once.

## The desktop

GNOME on Wayland, with GDM as the login screen. Fedora's GNOME defaults are
untouched; Floatfin changes appearance, the dock and a few sensible settings:

- **Dash to Dock** at the bottom, auto-hiding, with the favourites a normal day
  starts with.
- **AppIndicator** for tray icons, **Caffeine** for keeping the screen awake,
  **Just Perfection** for hiding shell elements, **GSConnect** for phones.
- Dark mode by default, Comic Relief 11 (Comic Mono 11 for anything
  monospaced), weekday and battery percentage in the
  clock, tap-to-click on touchpads.
- Night light off until you turn it on, screen blank after 5 minutes, suspend
  after 15 on AC.

Everything is a normal GNOME setting: **Settings**, **GNOME Tweaks** and
`gsettings` all work.

### Light, dark and auto

`floatfin appearance mode dark`, `light` or `toggle` switches the colour scheme.
`auto` follows whatever the system reports. The theme is designed dark-first,
but includes full light stylesheets.

### Keybindings

`/usr/share/floatfin/keybinds.txt` lists the shortcuts worth knowing, including
the Floatfin commands and the gaming launch options. GNOME's own shortcuts are
unchanged.

## Colours and theming

Three pieces make the look:

| Layer | Installed at | What it styles |
| :--- | :--- | :--- |
| Material GNOME | `/usr/share/themes/Material-Gnome` | GTK3, GTK4/libadwaita, GNOME Shell |
| Tela Circle | `/usr/share/icons/Tela-circle-dark` | application and folder icons |
| matugen | `/usr/bin/matugen` | generates the palette and renders the templates |

Material GNOME declares its colours once per toolkit from the same templates,
so the shell, legacy apps and modern apps cannot drift apart. Its presets live
in `themes/`, its top-bar layouts in `gnome-shell/layouts/`.

### Generate colours from a wallpaper

```bash
floatfin theme apply
```

This reads the current wallpaper, generates a Material 3 palette with matugen,
and rewrites the GTK3, GTK4 and GNOME Shell colour files in your user theme.
GTK apps change immediately; the shell picks it up at the next login. A
different image:

```bash
floatfin theme apply ~/Pictures/some-photo.jpg
```

### Generate colours from one colour

```bash
floatfin theme color '#4f6f52'
```

### Use a shipped palette

```bash
floatfin theme preset              # list them
floatfin theme preset Aqua-Abyss   # apply one
```

Presets do not need matugen; they are the theme's own ready-made palettes.

### Shape the palette

```bash
floatfin theme scheme vibrant    # tonal-spot (default), expressive, content,
                                 # fidelity, monochrome, neutral, rainbow
floatfin theme mode dark         # dark, light or auto
```

The scheme and mode apply the next time you generate colours.

### Change the top bar

```bash
floatfin theme layout              # list the layouts
floatfin theme layout unified-pill
```

The chosen layout is copied over `active-layout.css`, which the shell
stylesheet imports at its end. Log out and back in to see it.

### Refresh the theme copy

After an image update, the shipped theme may be newer than your copy. This
replaces `~/.themes/Material-Gnome` with the image's copy:

```bash
floatfin theme update
```

Your generated colours are replaced; generate them again afterwards.

### Why the shell needs a logout

GNOME Shell on Wayland cannot be restarted like a normal process. The User
Themes extension reloads when its theme name changes, which Floatfin triggers,
but the visible panel needs a new session to be reliable. GTK apps never need a
logout.

### Flatpaks

Flatpak apps cannot see `~/.themes` unless the sandbox is allowed to. Floatfin
grants read-only access once per user:

```bash
flatpak override --user --filesystem=xdg-config/gtk-4.0:ro \
  --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-data/themes:ro \
  --filesystem="$HOME/.themes:ro"
```

There is deliberately no `GTK_THEME` environment override: it breaks apps that
ignore it and freezes the theme for the rest.

## The Floatfin Appearance app

**Floatfin Appearance** (`floatfin-material`) is a GTK4/libadwaita window over
the same commands:

- colour from the wallpaper, from a picked colour, or from a shipped palette;
- mode and matugen scheme;
- wallpaper from the shipped set or any image, with an option to recolour in the
  same step;
- top-bar layout;
- performance mode and night light, with a temperature;
- one-click access to GNOME Tweaks, Extensions, Flatseal, Extension Manager and
  Disks.

It reads and writes user settings only. It never asks for a password and never
touches the immutable system.

## The Control Centre, news and the offline guide

**Floatfin Control Centre** (`floatfin-control-centre`) covers the system side
that usually needs a terminal on an immutable desktop:

- Edition, kernel, architecture and the current deployment, read from
  `bootc status` (or `rpm-ostree status` on an older deployment).
- Check for updates, download and stage an update, restart, or roll back to the
  previous deployment. The previous deployment always stays bootable.
- Firewall state, with a switch that enables `firewalld` (it is on in the
  image).
- Flatpak updates and removal of unused runtimes.
- Autostart entries from `~/.config/autostart` as switches.
- Per-user systemd services, enabled or disabled without root.
- The offline guide, searchable, with no browser and no network.

Every system change shows a confirmation dialog first, then asks for the
password through polkit. The app never builds a command from typed text.

**Floatfin News** (`floatfin-news`) opens the release notes bundled in the
image. The `floatfin-news.service` user unit shows one notification per image
version at login, and the notification opens the window. The news file is
`/usr/share/floatfin/news.json`.

The offline guide is also on disk at `/usr/share/floatfin/help/guide.md`, and
`docs.md` in the repository is the long version.

### Login screen wallpaper

GDM draws its background from its own account, from a file that account can
read, and from the system dconf database `/etc/dconf/db/gdm` — not from your
session. To put your wallpaper on the login screen:

```bash
floatfin gdm apply     # asks for your password once
floatfin gdm status    # what the login screen uses
floatfin gdm reset     # back to the image default
```

The helper copies the picture into `/var/lib/gdm/.local/share/backgrounds/`,
fixes its owner and SELinux label, writes
`/etc/dconf/db/gdm.d/99-floatfin-wallpaper` and recompiles the database with
`dconf update`. That path needs no gdm session bus, which is why it works from
a normal session. `floatfin gdm apply` reads the wallpaper from
`org.gnome.desktop.background picture-uri`, so it always matches what GNOME is
showing now. The Control Centre has the same two buttons.

The image also ships `/etc/dconf/db/gdm.d/01-floatfin-login`, so the login
screen is themed and uses the Floatfin wallpaper before any user applies their
own. That default is a separate database: it never overrides your choice.

The helper finds the account itself, so it works on Fedora (`gdm`,
`/var/lib/gdm`) and on Debian/Ubuntu (`Debian-gdm`, `/var/lib/gdm3`). Run it
directly if you prefer:

```bash
sudo /usr/libexec/floatfin/gdm-wallpaper
sudo /usr/libexec/floatfin/gdm-wallpaper --status
sudo /usr/libexec/floatfin/gdm-wallpaper --uri file:///home/you/Pictures/wall.png
sudo /usr/libexec/floatfin/gdm-wallpaper --dry-run
```

It does not run on every wallpaper change: that would ask for a password each
time. Apply it when you are happy with the wallpaper.

## The floatfin command

```text
floatfin wallpaper list|current|set|next|random|default
floatfin theme apply [image]
floatfin theme color <#RRGGBB>
floatfin theme preset [name]
floatfin theme layout [name]
floatfin theme mode dark|light|auto
floatfin theme scheme <type>
floatfin theme update
floatfin appearance show|mode|theme|icons|reset
floatfin night on|off|toggle|set|show
floatfin keyboard show|list|set|reset
floatfin performance on|off|status
floatfin doctor
floatfin material
floatfin centre
floatfin news
floatfin gdm apply
```

Wallpapers live in `/usr/share/backgrounds/floatfin`; `wallpaper set` accepts
any path. The default is `minimal-lake-vector-art.jpg`: the desktop, the lock
screen and the login screen all start there, and `wallpaper default` returns to
it after you have picked something else. `wallpaper set` and `wallpaper next`
change the desktop and the lock screen; the greeter follows only when you run
`floatfin gdm apply`, and `floatfin gdm reset` puts it back on the lake. Nothing
is locked, so **Settings → Appearance** works exactly the same way. Night light
is GNOME's own setting, so it also appears in **Settings → Displays**. Keyboard layouts use `gsettings` on
`org.gnome.desktop.input-sources`, which is what GNOME Settings edits.

`floatfin doctor` checks the theme files, the user copy, the GTK4 links, the
shell, the extension count and matugen, and exits non-zero if something is
missing.

Settings live in `~/.config/floatfin/` (`settings.conf`, plus
`theme-setup.done`).

## Applications

The image favours simple, native GTK4 apps, because a desktop with one visual
language is easier to use than a pile of toolkits:

- **Every day**: Files, Console, Text Editor, Papers (PDF), Loupe (images),
  Calculator, Characters, Clocks, Weather, Maps, Connections, Disks, System
  Monitor, Software, Disk Usage, Firmware, Seahorse, File Roller, Simple Scan,
  GParted, Firefox, Clapper, MPV, Celluloid, Transmission.
- **Productivity**: LibreOffice, Thunderbird, GIMP, Inkscape, OBS Studio,
  Snapshot.
- **Immutable-system tools**: GNOME Tweaks, Extensions, Flatseal, Extension
  Manager, Warehouse, Refine, Mission Center, Cockpit (browser at
  `https://localhost:9090`).
- **Terminal**: fish as the login shell, Starship, fastfetch, eza, bat, ripgrep,
  fd, fzf, zoxide, atuin, btop, helix, distrobox, podman.

For the system itself, **Floatfin Control Centre** handles updates, rollbacks,
the firewall, Flatpak maintenance, startup and the offline guide.

Install more apps with **Software** (Flatpak) or **Warehouse**. Fedora packages
can be layered:

```bash
sudo rpm-ostree install package-name
systemctl reboot
```

## Gaming and retrogaming

Installed: Steam, GameMode, Gamescope, MangoHud (with the 32-bit build), Vulkan
tools, Heroic, Lutris, Bottles, ProtonUp-Qt, GOverlay, RetroArch, and Universal
Blue's udev rules for 8BitDo, DualSense, DualShock, Switch Pro and Xbox pads.

Steam launch options that matter:

```text
mangohud %command%                                   # FPS overlay
gamescope -W 1920 -H 1080 -f -- %command%             # FSR, scaling, frame limit
gamemoderun %command%                                # priority (Steam does this)
```

Use ProtonUp-Qt for Proton-GE, GOverlay for MangoHud and vkBasalt profiles, and
RetroArch's **Online Updater** for emulator cores. Heroic handles Epic and GOG.

GameMode, MangoHud and Gamescope are native packages, so they match the kernel
and Mesa in the image. The launchers are Flatpaks, so a new Proton or emulator
release does not wait for an image build.

## Older and low-memory hardware

GNOME is comfortable on 4 GB with three additions, all in the image:

- **zram** (`/etc/systemd/zram-generator.conf`) gives compressed swap in RAM:
  half of memory, at most 4 GB, zstd.
- **earlyoom** (`/etc/default/earlyoom`) kills the largest offender when memory
  and swap are nearly gone, and is told never to prefer the shell, the session,
  PipeWire or systemd.
- **Performance mode** turns off GNOME animations and Dash to Dock animations:

```bash
floatfin performance on
```

The power profile switch in quick settings comes from Fedora's
`tuned-ppd`, which implements the `power-profiles-daemon` interface; `thermald`
handles Intel laptops that need it. For
weak GPUs, keep the default Fedora Mesa stack and use Gamescope's FSR rather
than upscaling in-game.

## Updates and rollback

Updates arrive as a new image:

```bash
sudo bootc update       # or: sudo rpm-ostree update
systemctl reboot
```

`rpm-ostreed-automatic.timer` and the Flatpak timers are enabled, so this can
also happen on its own. Flatpaks update separately through Software or
`flatpak update`.

Roll back from the boot menu, or:

```bash
sudo bootc rollback
systemctl reboot
```

The previous deployments are kept. Layered packages and `/etc` changes survive
an update; `/usr` is replaced wholesale.

After a big update, `floatfin theme update` refreshes your user copy of the
theme if the image's copy changed.

## Home, Flatpaks and Homebrew

`/home` is never part of the image. Homebrew is available through Universal
Blue's `ublue-brew`: the first user to log in gets it in `/home/linuxbrew`, and
formulae are managed with `brew`. A starter Brewfile ships in
`/usr/share/floatfin/homebrew/floatfin-cli.Brewfile`.

Flatpaks installed system-wide come from Flathub and are listed in Software.

## Troubleshooting

### The panel does not look Material

Log out and back in. The shell stylesheet loads when the session starts, and
the User Themes extension must be enabled:

```bash
gnome-extensions list --enabled
gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com
gsettings get org.gnome.shell.extensions.user-theme name   # 'Material-Gnome'
```

### A GTK app looks like Adwaita

Modern libadwaita apps read `~/.config/gtk-4.0`, not `~/.themes`. Check the
links and recreate them:

```bash
ls -l ~/.config/gtk-4.0
floatfin theme update
```

A Flatpak also needs the read-only grants; re-run
`/usr/libexec/floatfin/theme-setup --force`.

### The colours did not change

matugen may be missing or the image may be unreadable:

```bash
floatfin doctor
matugen image ~/Pictures/test.jpg -c /usr/share/floatfin/matugen.toml
```

If matugen fails, use a shipped palette: `floatfin theme preset`.

### Night light does nothing

It is GNOME's own setting. Check it in **Settings → Displays → Night Light**, or:

```bash
floatfin night show
```

### No dock

Dash to Dock is an extension:

```bash
gnome-extensions enable dash-to-dock@micxgx.gmail.com
```

### Reset an appearance setting

```bash
floatfin appearance reset
gsettings reset-recursively org.gnome.desktop.interface
```

Or delete `~/.config/gtk-4.0` and `~/.themes/Material-Gnome`, then log in again.

### The firewall is blocking something

`firewalld` is on by default. Check the state and open a port only if you mean
to:

```bash
systemctl status firewalld
sudo firewall-cmd --add-service=mdns --permanent
```

Floatfin Control Centre shows the state and can enable the firewall if it was
turned off.

### The machine froze under memory pressure

`earlyoom` should have prevented it; check its log:

```bash
journalctl -u earlyoom -b
```

### Logs

```bash
journalctl -b -p err            # this boot's errors
journalctl --user -u floatfin-theme-setup -b
```

## Building the image

```bash
./build-image.sh recipes/floatfin-stable.yml
```

Requires Podman and the `bluebuild` CLI (`cargo install bluebuild`, or use the
GitHub Actions workflows). `BUILD_DRIVER=docker` switches the driver,
`BB_SKIP_VALIDATION=1` skips schema validation.

Build-time checks fail the image rather than ship a broken desktop: the theme
files, icon theme, dconf defaults, `floatfin` syntax, the GTK4 app compilation
and the matugen config are all verified by `check-gnome-config.sh`.

## Project layout

```text
recipes/
  floatfin-stable.yml / floatfin-latest.yml   channel definitions
  features/
    floatfin.yml          the module list every channel shares
    gnome-desktop.yml     GNOME session tools, extensions, first-party apps
    material-theme.yml    theme, icons, matugen, GTK4 dependencies
    desktop-apps.yml      everyday and productivity apps
    gaming.yml            Steam, launchers, RetroArch
    low-end.yml           zram, earlyoom, power profiles
    overrides.yml         services, OS identity, build checks
    ...                   codecs, fonts, terminal, devops, brew, cockpit,
                          virtualization, integration, universal-blue
files/
  scripts/                build-time installers and checks
  system/                 everything copied into the image:
    etc/dconf             Material theme, dock and extension defaults
    etc/systemd           zram
    usr/bin/floatfin      the command
    usr/bin/floatfin-material        the GTK4 appearance app
    usr/bin/floatfin-control-centre  system, updates, firewall, help
    usr/bin/floatfin-news            release notes and the login notice
    usr/libexec/floatfin  first-login setup and the shell helper
    usr/share/floatfin    matugen config, shortcuts, Brewfile, news, help
installer/                live ISO payload
.github/workflows/        daily builds, ISO builds, validation
```

## Credits

Fedora Project, Universal Blue, GNOME, BlueBuild.
[Material GNOME](https://github.com/SakibShahariar/material-gnome-theme) by
Sakib Shahariar (GPL-3.0), [Tela Circle](https://github.com/vinceliuice/Tela-circle-icon-theme)
by vinceliuice, [matugen](https://github.com/InioX/matugen) by InioX.
The Floatfin dog is the project's mascot. Wallpapers from Pexels and Wallhaven,
plus the shipped vector lake.

Floatfin is an unofficial personal project and is not affiliated with the
Fedora Project or Universal Blue.
