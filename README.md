# Floatblue

A GNOME desktop image built on Universal Blue's Silverblue main with
[BlueBuild](https://blue-build.org): the themes, apps and settings are already
in place on first boot, and every update is an atomic bootc switch.

## What it is

Fedora Atomic with its configuration baked in. Defaults live in `/etc`, themes
in `/usr/share`, no Fedora package is patched. The previous deployment stays in
the boot menu and `sudo bootc rollback` returns to it.

## What it includes

- **Desktop**: GNOME with a dock, Flat Remix in eight accents (light and dark),
  the blue icon set, 54 wallpapers, Inter and JetBrains Mono, five one-command
  layouts, and a boot splash carrying the Floatblue mark.
- **Apps**: Firefox, Ptyxis, Files, LibreOffice, Thunderbird, VSCodium, GIMP,
  Inkscape, OBS Studio, Steam, Heroic, Lutris, RetroArch, plus Bazaar, Flatseal
  and Warehouse for software.
- **Security**: AIDE, auditd, rkhunter, Lynis, ClamAV, YARA, Suricata, OpenSCAP,
  nmap, Wireshark, firejail, and kernel hardening adapted from
  [secureblue](https://secureblue.dev): hardened sysctls, a blacklist of unused
  kernel modules, no core dumps, and MAC addresses hidden while scanning for
  Wi-Fi. A corporate layer adds an audit baseline, hardened SSH defaults and the
  AD/FreeIPA identity packages.
- **Tools**: `floatblue` for themes, wallpapers, layouts, updates and a system
  check; a GTK4 control centre, Appearance app and first-login tour.
- **Shell**: fish, Starship, eza, bat, ripgrep, fzf, zoxide, helix, btop.

The full command reference and the wallpaper credits are in
[docs.md](docs.md).

## Channels

| Channel | Base | Image |
| :--- | :--- | :--- |
| `gts` | Silverblue main, the `gts` tag | `ghcr.io/floatingskies/floatblue:gts` |
| `stable` | Silverblue main, Fedora 44 | `ghcr.io/floatingskies/floatblue:stable` |
| `latest` | Silverblue main, newest tag | `ghcr.io/floatingskies/floatblue:latest` |

All three carry the same desktop; they differ only in how fast the Fedora base
moves.

## Team tags

Built on `latest`, each one adds its side of a security exercise to the same
desktop and writes the tag to `/etc/floatblue/team`:

| Tag | What it adds |
| :--- | :--- |
| `red-team` | Pentesting: ettercap, dsniff, medusa, sslscan, swaks, SNMP, LDAP, crack |
| `blue-team` | Defending and reporting: logwatch, psacct, dcfldd, OpenSCAP helpers, a Jinja/pandas/WeasyPrint report chain |
| `purple-team` | Both of the above, plus checksec and bpftrace |
| `dx` | Developer experience: Node/TypeScript, .NET/C#, Python, Go, Rust, GTK, Android, Godot and Blender |

The larger red and blue team stacks -- Metasploit, Caldera, Sliver, BloodHound,
Wazuh, TheHive, MISP, Volatility and the rest -- are reached through
`yogurt lab`, which asks for authorisation before it starts anything and keeps
the tools in containers. **This is not a toy:** use them only on systems you own
or have written permission to test.

## MacBook tags

Every channel and every team tag has a MacBook variant: `macbook` (latest),
`stable-macbook`, `gts-macbook`, `red-team-macbook`, `blue-team-macbook` and
`purple-team-macbook`. They add the Broadcom Wi-Fi and FaceTime HD drivers, and
are `linux/amd64` only.

## Install

From any Fedora Atomic, bootc or Universal Blue system:

```bash
sudo bootc switch ghcr.io/floatingskies/floatblue:stable
systemctl reboot
```

Home is untouched. Verify a published image with:

```bash
cosign verify --key cosign.pub ghcr.io/floatingskies/floatblue:stable
```

## Where the code lives

The project is published by [Float Labs](https://github.com/float-labs-devel) as
separate repositories:

| Repository | What is in it |
| :--- | :--- |
| [floatblue](https://github.com/float-labs-devel/floatblue) | this repository: the recipes, modules, workflows, installer and the site |
| [floatblue-apps](https://github.com/float-labs-devel/floatblue-apps) | the nine GTK4 apps, their desktop entries and icons, the translation catalogues |
| [yogurt](https://github.com/float-labs-devel/yogurt) | the command line (it was the `floatblue` command; that name still works) |
| [floatblue-components](https://github.com/float-labs-devel/floatblue-components) | the desktop payload: GNOME defaults, helper scripts, wallpapers, boot and greeter files |

Until the image build pulls them as submodules, this repository carries a copy
of each under `files/`, so a build never depends on another repository being
reachable. Change the copy here when you change a component, and mirror it to
the component's repository.

## Build

```bash
bluebuild build recipes/floatblue-stable.yml
# or
./build-image.sh recipes/floatblue-stable.yml
```

## Credits

[Fedora](https://fedoraproject.org),
[Universal Blue](https://universal-blue.org), GNOME,
[BlueBuild](https://blue-build.org) and
[secureblue](https://secureblue.dev) for the hardening.
[Flat Remix](https://github.com/daniruiz/flat-remix-gtk) by Daniel Ruiz de
Toledo (GPL-3.0; icons CC-BY-NC-SA), [Inter](https://rsms.me/inter/) by Rasmus
Andersson, [JetBrains Mono](https://www.jetbrains.com/lp/mono/) by JetBrains.
A personal project, not a distribution; not affiliated with Fedora or Universal
Blue.
