# Cerasus

A GNOME image I build for myself. It's Fedora Atomic with the setup I'd otherwise
redo after every install already done: Material You colours pulled from your
wallpaper, a dock, the apps I actually use, the games I actually play, and a
terminal that doesn't fight me.

This is a hobby project. No company, no road map, no affiliation with Fedora or
Universal Blue — just me standing on their work and sharing the image in case
it's useful to someone else.

**[User guide](docs.md)** covers the desktop, the `cherry` command, the
appearance app, updates and troubleshooting.

## Why I made it

I like the immutable model: an update replaces the whole system and the old one
stays in the boot menu if something goes wrong. What I don't like is doing the
same setup dance after every install. So Cerasus layers configuration into
`/etc` and themes into `/usr/share` instead of patching Fedora packages. When
the base improves, an update just picks it up.

The base is Universal Blue's Silverblue main, which already brings the codecs,
RPM Fusion, hardware decode, controller rules and automatic updates. Cerasus
adds the look, the apps and a few small tools. It also tries not to be rude to
old hardware: zram, earlyoom, thermal management and a performance mode are in
there.

## The look

Four desktop layouts (GNOME, macOS, Windows, Android) move the dock and the
window buttons in one step, from Appearance or
`cherry appearance layout`.

I let [matugen](https://github.com/InioX/matugen) steal the palette from whatever
wallpaper you pick. It feeds [Material GNOME](https://github.com/SakibShahariar/material-gnome-theme),
GTK3, GTK4 and the shell, so the whole desktop agrees. Tela Circle icons match,
Inter sets the desktop and JetBrains Mono the terminal, and fourteen ready-made palettes ship
for days when you don't want to generate one.

It opens on a pale vector lake because it's quiet behind windows and gives
matugen a soft palette. Change it with `cherry wallpaper set` (or
`next`/`random`), in Settings, or in **Cerasus Appearance**, a GTK4 app that
does the same things as the CLI.

The mark is a cherry, drawn as braille in `/usr/share/cerasus/ascii.txt` and
rendered from those same dots into the launcher, the boot splash, the login
fallback and the website. The same file is the fastfetch logo, so the card in
the terminal and the icon in the dock are literally the same artwork.

The terminal is black and white: a three-grey Starship prompt, matching `eza`
and fzf colours, and the ASCII card. Slate, a cold grey GNOME Shell theme with
no accent colour, is installed next to Material You; `cherry theme shell` lists
both and their light and dark variants.

## What's in it

| | |
| :--- | :--- |
| Desktop | GNOME on Wayland, GDM, User Themes, Dash to Dock, AppIndicator, Caffeine, Just Perfection, GSConnect |
| Look | Material GNOME and Slate shell themes, Tela Circle icons, Inter and JetBrains Mono fonts, matugen, `cherry-material` (GTK4) |
| Day to day | Files, Ptyxis, Notes, Papers, Loupe, Calculator, Clocks, Web Apps, Weather, Maps, Disks, Firefox, Transmission |
| Work | LibreOffice, Thunderbird, GIMP, Inkscape, OBS Studio, Snapshot |
| Games | Steam, GameMode, Gamescope, MangoHud (including 32-bit), Vulkan tools, Heroic, Lutris, Bottles, ProtonUp-Qt, GOverlay |
| Old consoles | RetroArch with its core downloader |
| Slow laptops | zram swap, earlyoom, power profiles, thermal daemon, performance mode |
| System stuff | Cerasus Control Centre (updates, rollback, firewall, Flatpaks, services, login-screen wallpaper, offline guide), Cerasus News, Bazaar, Refine, Extension Manager, Flatseal, Warehouse, Mission Center, Cockpit |
| Shell | fish as the login shell, Starship, fastfetch, eza, bat, ripgrep, fzf, zoxide, atuin, helix, btop |

## Two channels

| Channel | Base | Image |
| :--- | :--- | :--- |
| `stable` | Universal Blue Silverblue main, Fedora 44 | `ghcr.io/floatingskies/cerasus:stable` |
| `latest` | Universal Blue Silverblue main, newest tag | `ghcr.io/floatingskies/cerasus:latest` |

Same desktop in both. `stable` follows the Fedora release; `latest` is whatever
the last successful build produced.

## Install

From an existing Fedora Atomic, bootc or Universal Blue system:

```bash
sudo bootc switch ghcr.io/floatingskies/cerasus:stable
systemctl reboot
```

Swap `stable` for `latest` if you want the newest build. Your home directory is
untouched. If you hate it, `sudo bootc rollback` or pick the previous deployment
in the boot menu.

Verify a published image:

```bash
cosign verify --key cosign.pub ghcr.io/floatingskies/cerasus:stable
```

The **Build Live ISOs** workflow makes `cerasus-stable-live-amd64.iso` and
`cerasus-latest-live-amd64.iso`. Check the artifact with
`sha256sum -c *.iso-CHECKSUM`, then write it to a stick. Full instructions are
in [docs.md](docs.md#live-iso).

## Use it

```bash
cherry wallpaper list         # the shipped set, and the default's name
cherry wallpaper set <name>   # desktop and lock screen; any image path works
cherry theme apply            # colours from the current wallpaper
cherry theme preset           # or one of the shipped palettes
cherry theme layout           # change the top bar
cherry theme shell            # Slate or Material, light and dark
cherry appearance mode light  # light, dark, or follow the system
cherry performance on         # turn animations down on older hardware
cherry night on               # GNOME night light
cherry theme contrast         # is secondary text readable in this palette?
cherry appearance layout macos  # or gnome, windows, android, reset
cherry notes                  # Markdown notebook
cherry calculator             # history and unit conversion
cherry clocks                 # world clocks, timer, stopwatch
cherry webapps                # make a website an app-grid entry
cherry shortcuts              # the shortcut sheet, searchable by word
cherry_cd / cherry_edit       # fzf helpers, in bash, zsh and fish
cherry diag                   # a read-only support report to share
cherry doctor                 # check the theme, shell, extras and Android
cherry tour                   # the first-run setup, again
cherry-material               # the same things in a GTK4 window
cherry centre                 # updates, firewall, Flatpaks, services, guide
cherry waydroid setup         # guided Android setup, firewall included
cherry news                   # what changed in this image
cherry gdm apply              # put your wallpaper on the login screen
```

Refine, Extension Manager, Flatseal and Mission Center are installed for
everything else. `cherry help` lists every command, and `cherry shortcuts`
(or `/usr/share/cerasus/keybinds.txt`) lists the shortcuts.

## Build it yourself

```bash
./build-image.sh recipes/cerasus-stable.yml
```

The default recipe is `recipes/cerasus-stable.yml`, and both recipes include
`recipes/features/cerasus.yml`. `build-image.sh` uses Podman and the BlueBuild
CLI; set `BUILD_DRIVER=docker` if you prefer Docker.

The theme and icon theme are pinned by commit in
`files/scripts/install-material-theme.sh`, and matugen comes from its release in
`files/scripts/install-matugen.sh`. Both run at build time, so an installed
system doesn't need to download its look on first boot.

## Things worth knowing

- Fedora packages aren't patched. Config lives in `/etc` and the theme in
  `/usr/share`, so a base update can do its job without wiping the setup.
- The theme is copied to `~/.themes` on first login. Colours are per user and
  changeable without root; `cherry theme update` refreshes the copy after an
  image update.
- Flatpaks get read-only access to the GTK config and theme directories on
  first login. There's deliberately no `GTK_THEME` override.
- No `libdvdcss`, so encrypted DVDs are out.
- The shell stylesheet reloads at login; GTK apps pick up colours immediately.

## Credits

This stands on [Fedora](https://fedoraproject.org), [Universal Blue](https://universal-blue.org),
GNOME and [BlueBuild](https://blue-build.org). The theme is
[SakibShahariar's material-gnome-theme](https://github.com/SakibShahariar/material-gnome-theme)
(GPL-3.0), the icons are [Tela Circle](https://github.com/vinceliuice/Tela-circle-icon-theme),
and the colour engine is [matugen](https://github.com/InioX/matugen). The live
ISO build follows the titanoboa and Universal Blue installer approach.

The Cerasus cherry is a braille drawing; the PNG mark is rendered from it.
Wallpapers come from Pexels and Wallhaven, plus the shipped vector lake. None of this is official or affiliated with Fedora or
Universal Blue.
