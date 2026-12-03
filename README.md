# Cerasus

A GNOME image I build for myself. It's Fedora Atomic with the setup I'd otherwise
redo after every install already done: eight Arc colours with a panel that
matches them, a dock, the apps I actually use, the games I actually play, and a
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

The theme is the kiro-arc build of [Arc](https://github.com/erikdubois/nemesis_repo/tree/main/x86_64):
eight colours, each with a light and a dark theme, and a GNOME Shell stylesheet
generated for every one of them so the panel matches the GTK apps instead of
staying blue. Surpa is the icon theme, Inter sets the desktop and JetBrains Mono
the terminal.

It opens on a pale vector lake because it's quiet behind windows. Change it with
`cherry wallpaper set` (or `next`/`random`), in Settings, or in **Cerasus
Appearance**, a GTK4 app that does the same things as the CLI.

The mark is a cherry, drawn as braille in `/usr/share/cerasus/ascii.txt` and
rendered from those same dots into the launcher, the boot splash, the login
fallback and the website. The same file is the fastfetch logo, so the card in
the terminal and the icon in the dock are literally the same artwork.

The terminal is black and white: a three-grey Starship prompt, matching `eza`
and fzf colours, and the ASCII card. Slate, a cold grey GNOME Shell theme with
no accent colour, is installed next to the Arc themes; `cherry theme shell`
lists both and their light and dark variants.

## What's in it

| | |
| :--- | :--- |
| Desktop | GNOME on Wayland, GDM, User Themes, Dash to Dock, AppIndicator, Caffeine, Just Perfection, GSConnect |
| Look | Arc (eight colours, light and dark) and Slate shell themes, Surpa icons, Inter and JetBrains Mono fonts, `cherry-material` (GTK4) |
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
cherry theme color            # the eight Arc colours; add one to apply it
cherry theme mode dark        # light, dark, or follow the system
cherry theme shell            # Slate or Arc, light and dark
cherry appearance layout      # change the desktop layout
cherry performance on         # turn animations down on older hardware
cherry night on               # GNOME night light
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

The Arc themes are pinned Arch packages from the Nemesis repository, fetched at
a fixed commit by `files/scripts/install-arc-themes.sh`, and Surpa comes from
the vendored tarball in `files/art/` through `files/scripts/install-surpa-icons.sh`.
Both run at build time, so an installed system doesn't need to download its look
on first boot.

## Things worth knowing

- Fedora packages aren't patched. Config lives in `/etc` and the theme in
  `/usr/share`, so a base update can do its job without wiping the setup.
- The themes stay in `/usr/share/themes` and are chosen per user, so the colour
  is changeable without root; `/usr/libexec/cerasus/theme-setup --force` rewrites
  the links if they break.
- Flatpaks get read-only access to the GTK config and theme directories on
  first login. There's deliberately no `GTK_THEME` override.
- No `libdvdcss`, so encrypted DVDs are out.
- The shell stylesheet reloads at login; GTK apps pick up colours immediately.

## Credits

This stands on [Fedora](https://fedoraproject.org), [Universal Blue](https://universal-blue.org),
GNOME and [BlueBuild](https://blue-build.org). The themes are
[Arc as packaged by Erik Dubois](https://github.com/erikdubois/nemesis_repo/tree/main/x86_64)
(GPL-3.0), the icons are Surpa (CC-BY-NC-SA, licenses installed with them),
[Inter](https://rsms.me/inter/) is by Rasmus Andersson and
[JetBrains Mono](https://www.jetbrains.com/lp/mono/) by JetBrains. The live ISO
build follows the titanoboa and Universal Blue installer approach.

The Cerasus cherry is a braille drawing; the PNG mark is rendered from it.
Wallpapers come from Pexels and Wallhaven, plus the shipped vector lake. None of this is official or affiliated with Fedora or
Universal Blue.
