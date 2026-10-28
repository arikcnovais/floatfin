# floatfin &nbsp; [![bluebuild build badge](https://github.com/arikcnovais/floatfin/actions/workflows/build-daily.yml/badge.svg)](https://github.com/arikcnovais/floatfin/actions/workflows/build-daily.yml)

Immutable, signed desktop images for people who do sysadmin, devops or gaming work and would rather not spend the first week configuring the machine. Built with [BlueBuild](https://blue-build.org) on [Bluefin DX](https://projectbluefin.io) and [Bazzite (GNOME)](https://bazzite.gg), so every change lives in the image instead of in a pile of post-install notes.

The otter marks the terminal-first edition. The base is the usual rock-solid immutable system, but the shell, the tooling and the first-run guidance all assume you will open a terminal sooner or later. Type `float` and a small wizard takes you from a fresh install to the power tools.

<p align="center"><img src="branding/floatfin.png" alt="Floatfin, the otter" width="320"></p>

## What you get

**Remote administration on day one.** Cockpit answers at `https://<host>:9090`, `sshd` is socket-activated so it costs nothing idle, and the everyday diagnostic tools are already there: tmux, btop, iotop, ncdu, strace, nmap, tcpdump, rsync, mtr, smartctl.

**A terminal that is set up already.** fish with Starship and Fira Code, aliases that map `ls`, `cat` and `top` to eza, bat and btop, zoxide for moving around, and the `float` wizard with three levels: a tour for newcomers, a workbench for containers, Homebrew, SSH and Cockpit, and system tools for bootc, cosign and audits. GNU coreutils stays installed, so your scripts and recovery shells behave the way you expect.

**Otter Shell, a GNOME that ships finished.** Blur my Shell, Clipboard History, Tiling Shell, Just Perfection, Space Bar, Alphabetical App Grid, Caffeine, Weather or Not and Accent Icons are installed system-wide and enabled for every user. Login goes straight to the desktop, animations are off, workspaces are numbered, tiled windows get a small gap, and `Super+Shift+V` opens clipboard history. Each extension keeps its normal preferences screen, so anything you dislike can be turned off. The GNOME apps (Calendar, Clocks, Contacts, Maps, Weather, Calculator, Text Editor, Characters, seahorse) come from RPMs, not flatpaks.

**Lean by default.** Games, media and VM extras, the polling system monitor extension, Bluetooth, remote desktop, ModemManager, ABRT and PackageKit are removed or disabled. Both Tracker and LocalSearch are masked, animations are off, and swap, cache and BBR are tuned. It idles well below a stock desktop image.

**A workbench for containers and development.** VS Code, rootless Docker and podman, distrobox for other distributions' packages sharing your home directory, Homebrew for CLI tools without root, and libvirt with virt-manager for VMs. A layer of Rust replacements ships as stock Fedora RPMs: uutils coreutils, sudo-rs, procs, dust, difftastic, hexyl, delta, tealdeer, atuin, uv, plus nushell and helix. Flathub works if you want it, but nothing is preinstalled.

**Gaming.** Steam, GameMode, Gamescope, Mangohud with 32-bit support, and the Vulkan tools. `gamemoderun %command%` and `MANGOHUD=1 %command%` work as Steam launch options.

## Install

From any Fedora Atomic or Universal Blue image:

```bash
sudo bootc switch ghcr.io/arikcnovais/floatfin:latest --enforce-container-sigpolicy
systemctl reboot
```

## Images

| Tag | Base | Schedule | Use |
| :--- | :--- | :--- | :--- |
| `floatfin:gts` | Bluefin GTS | weekly | production / enterprise |
| `floatfin:stable` | Bluefin Stable | weekly | daily driver |
| `floatfin:latest` | Bluefin Latest | daily | newest features |
| `floatite:latest` | Bazzite DX GNOME | daily | gaming / handheld |
| `floatfin-silverblue:gts` | Silverblue 43 | weekly | backup edition |
| `floatfin-silverblue:latest` (also `stable`) | Silverblue 44 | daily | backup edition |

The Silverblue editions are the backup plan. They carry the same customizations (terminal tools, the `float` wizard, Homebrew, distrobox, the dock, Cockpit and SSH sockets, the otter branding) on stock Fedora Silverblue, one release behind and without a Universal Blue base. If Bluefin ever goes away, `sudo bootc switch ghcr.io/arikcnovais/floatfin-silverblue:latest` and nothing changes for you.

## Live ISO

Trigger the **Build Live ISOs** workflow in Actions, open the latest successful run and download the `*-live` artifact. It is kept for 7 days, and GitHub requires a free account to download workflow artifacts, so these are not public links. Boot it and choose **Install to Disk**. Secure Boot is supported.

To build an ISO locally instead:

```bash
./download-iso.sh floatfin gts    # tag: gts, stable or latest
```

Set `IMAGE_REPO` if you build from a different registry or owner.

## First commands

```bash
float                           # the wizard: tour, workbench, power tools
ssh <host>                      # remote shell, socket-activated
https://<host>:9090             # Cockpit admin web UI
distrobox enter fedora          # a full Fedora container that shares your home
distrobox enter ubuntu -- bash  # or any other distribution
brew install <pkg>              # CLI tools without root
uu ls -la                       # Rust coreutils, GNU coreutils still installed
procs                           # ps replacement
dust                            # du replacement
tldr tar                        # community man pages
gamemoderun %command%           # per-game CPU and I/O priority
MANGOHUD=1 %command%            # per-game performance overlay
```

## Verify and build

```bash
cosign verify --key cosign.pub ghcr.io/arikcnovais/floatfin:gts
./build-image.sh recipes/floatfin-gts.yml
```

`build-image.sh` drives Podman through the [BlueBuild CLI](https://blue-build.org). If you do not have `bluebuild` installed, the GitHub Actions workflows are the simplest way to build.
