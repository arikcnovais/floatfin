# Floatblue

A GNOME desktop image built on Universal Blue Silverblue, set up the way I want
it on first boot: Flat Remix colours and icons, a dock, the apps I use, and a
terminal that stays out of the way.

Built with [BlueBuild](https://blue-build.org). A personal project, not a
distribution — no company, no affiliation with Fedora or Universal Blue.

**[User guide](docs.md)** covers the desktop, the `floatblue` command, the
appearance app, updates and troubleshooting. The website is at
<https://floatingskies.github.io/floatblue/>.

## What it is

Fedora Atomic with the configuration already in place. The desktop reads its
defaults from `/etc` and its themes from `/usr/share`; no Fedora package is
patched, so a base update improves the image instead of fighting it. Updates are
atomic and the previous deployment stays in the boot menu.

## The look

- **Flat Remix**, eight accent colours, each with a light and a dark GTK sheet.
  The GNOME Shell uses Flat Remix's own sheet and follows day and night; GTK4
  apps get Flat Remix's `libadwaita/gtk.css`, so they follow the theme too.
- **Icons**: Flat Remix's blue set, plus one icon per Floatblue app drawn as the
  Floatblue mark and the app's own object.
- **Wallpapers**: 26 images, twenty photographs (ten places with a day and a
  night picture each) plus six of Kali's own wallpapers, cropped free of the
  Kali mark.
- **Fonts**: Inter for the desktop, JetBrains Mono for the terminal.
- **Layouts**: GNOME, macOS, Windows, Android or a tiling shape, one command each.

The mark is `files/art/floatblue-logo.png`: the same file is the pixmap set, the
launcher icon, the website logo and the terminal card, so it is never redrawn.
The boot screen is Fedora's spinner, unmodified.

## The apps

| | |
| :--- | :--- |
| Day to day | Files, Ptyxis, Notes, Papers, Loupe, Calculator, Clocks, Web Apps, Weather, Maps, Firefox, Transmission |
| Work | LibreOffice, Thunderbird, CherryTree, VSCodium, GIMP, Inkscape, OBS Studio |
| Security | blue, red and purple team toolset: AIDE, auditd, rkhunter, Lynis, ClamAV, YARA, Suricata, OpenSCAP, nmap, masscan, aircrack-ng, Hydra, John, Hashcat, radare2, impacket, Scapy, Wireshark, tcpdump, firejail |
| Games | Steam, GameMode, Gamescope, MangoHud, Heroic, Lutris, Bottles, ProtonUp-Qt, GOverlay, RetroArch |
| System | Floatblue Control Centre, News, Appearance, Bazaar, Refine, Extension Manager, Flatseal, Warehouse, Mission Center |
| Shell | fish, Starship, fastfetch, eza, bat, ripgrep, fzf, zoxide, atuin, helix, btop |

Every security package is available in Fedora 44 and 45, so the slow and the fast
channel install the same list.

## Channels

| Channel | Base | Image |
| :--- | :--- | :--- |
| `gts` | Silverblue main, the `gts` tag | `ghcr.io/floatingskies/floatblue:gts` |
| `stable` | Silverblue main, Fedora 44 | `ghcr.io/floatingskies/floatblue:stable` |
| `latest` | Silverblue main, newest tag | `ghcr.io/floatingskies/floatblue:latest` |

Same desktop in all three. `gts` moves slowest, `stable` follows the Fedora 44
base, `latest` is the last successful build.

## Install

From any Fedora Atomic, bootc or Universal Blue system:

```bash
sudo bootc switch ghcr.io/floatingskies/floatblue:stable
systemctl reboot
```

Your home directory is untouched. `sudo bootc rollback` undoes it.

Verify a published image:

```bash
cosign verify --key cosign.pub ghcr.io/floatingskies/floatblue:stable
```

The **Build Live ISOs** workflow produces
`floatblue-<channel>-live-amd64.iso`; check it with
`sha256sum -c *.iso-CHECKSUM` and write it with Ventoy, Rufus or balenaEtcher.
Full instructions are in [docs.md](docs.md#live-iso).

## Use it

```bash
floatblue wallpaper next          # or set <name>, list, random
floatblue theme color teal        # eight colours; theme mode dark|light|auto
floatblue appearance layout       # gnome, macos, windows, android, tiling
floatblue performance on          # quieter animations on older hardware
floatblue centre                  # updates, firewall, Flatpaks, services, guide
floatblue doctor                  # check the theme, shell and extras
floatblue help                    # every command
```

**Floatblue Appearance** is the same set in a GTK4 window, and
`floatblue shortcuts` is the keyboard sheet. `floatblue-material` opens
Appearance; `floatblue tour` runs the first-login setup again.

## Build it yourself

```bash
./build-image.sh recipes/floatblue-stable.yml
```

The Flat Remix GTK, shell and icon repositories are pinned to fixed commits and
fetched at build time, so an installed system never downloads its look.

## Credits

[Fedora](https://fedoraproject.org), [Universal Blue](https://universal-blue.org),
GNOME and [BlueBuild](https://blue-build.org). The theme and icons are
[Flat Remix](https://github.com/daniruiz/flat-remix-gtk) by Daniel Ruiz de Toledo
(GPL-3.0; icons CC-BY-NC-SA), [Inter](https://rsms.me/inter/) by Rasmus
Andersson, [JetBrains Mono](https://www.jetbrains.com/lp/mono/) by JetBrains, and
the Kali wallpapers by [Kali Linux](https://www.kali.org). Wallpaper photographs
and their licences are listed in [docs.md](docs.md#credits).
