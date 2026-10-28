# floatfin &nbsp; [![bluebuild build badge](https://github.com/arikcnovais/floatfin/actions/workflows/build-daily.yml/badge.svg)](https://github.com/arikcnovais/floatfin/actions/workflows/build-daily.yml)

Immutable, signed, bootable-container desktop images tuned for **sysadmin / devops work and gaming**. Built on [Bluefin DX](https://projectbluefin.io) and [Bazzite (GNOME)](https://bazzite.gg) with [BlueBuild](https://blue-build.org); every tweak is baked in at build time.

**Ours is the *wizard-fox* terminal-first edition**: same rock-solid immutable base, but the terminal is a first-class citizen and every skill level has a door. Type `float` in any terminal and the wizard walks you from first boot to power-user tricks.

<p align="center"><img src="branding/foxy.png" alt="Floatfin — the wizard fox" width="320"></p>

## Why you'd want this

- **A real admin console out of the box** — [Cockpit](https://cockpit-project.org) (system/storage/network/containers web UI) enabled on boot at `https://<host>:9090`, `sshd` enabled, and a full CLI battery: `ansible-core`, `tmux`, `btop`, `htop`, `iotop`, `ncdu`, `lsof`, `psmisc`, `strace`, `nmap`, `tcpdump`, `rsync`, `sysstat`, `iperf3`, `mtr`, `smartctl`…
- **Terminal-first, but friendly** — curated **fish** + **Starship** prompt in Fira Code (the Silverblue edition uses a clean fish fallback): `ls`/`cat`/`top` already map to `eza`/`bat`/`btop`, `cd` jumps with zoxide, and the **`float` wizard** walks you through three tiers: *the easy tour* (updates, installs, GNOME Tour), *the workbench* (distrobox, Homebrew, podman, ssh, Cockpit) and *system power tools* (bootc rebase/rollback, cosign verify, audits). Beginners aren't an afterthought.
- **Rust-first CLI layer** — stock Fedora RPMs, no COPRs: **uutils coreutils** (`uu ls`, `uu cp`…), **sudo-rs**, `procs` (ps), `dust` (du), `difftastic` (diff), `hexyl`, `delta`, `tealdeer` (`tldr`), `just`, `hyperfine`, `tokei`, `gitui`, `onefetch`, `atuin`, `glow`, `uv`, `ruff`, plus `nushell` and `helix`. GNU coreutils and sudo stay installed, so scripts, recovery shells and muscle memory keep working.
- **The whole GNOME core, native RPMs** — Calendar, Clocks, Contacts, Maps, Weather, Connections, Calculator, Characters, Text Editor, `seahorse`… plus the interactive **GNOME Tour** for first-timers. No flatpaks baked in; search providers wired up for the installed set.
- **Otter Shell — GNOME, curated** — the desktop ships finished, not bare. **Blur my Shell**, **Clipboard History**, **Tiling Shell**, **Just Perfection**, **Space Bar**, **Alphabetical App Grid**, **Caffeine** and **Accent Icons** are installed system-wide *and enabled*, with tasteful defaults (animations off, boot to the desktop instead of the overview, numbered workspaces, a searchable clipboard history on `Super+Shift+V`, 4 px tiling gaps). Every extension keeps its own preferences, so anyone can dial it back.
- **Lighter than stock GNOME** — idle RAM well below a stock desktop image: games, media/VM extras, the polling system-monitor extension, Bluetooth, remote desktop, ModemManager, ABRT, PackageKit and both the old **Tracker** and new **LocalSearch** indexers are removed or disabled; animations off; tuned swap/cache + BBR networking.
- **Devops workbench** — Bluefin DX base: VS Code, rootless Docker + podman, Homebrew. On top: `podman.socket`, `podman-compose`, **`distrobox`**, `buildah`, `skopeo`, `gh`, `git-lfs`, `yq`, `bat`, `eza`, `duf`, `fzf`, `ripgrep`, `fd-find`, `nodejs`/`npm`/`python3-pip`.
- **Homebrew ready** — install CLI tools without root: `brew install <pkg>`. Flatpak covers GUI apps and `distrobox` covers other distros' package managers.
- **KVM virtualization** — libvirt, `virt-manager` and VM tooling ready to go.
- **Gaming ready** — Steam (Bluefin builds), **GameMode**, **Gamescope**, **Mangohud** (32-bit included), Vulkan tools.
- **Flatpak-ready, zero flatpaks shipped** — Flathub works; nothing baked in. Dock shows only native apps.

## Install (from any Fedora Atomic / Universal Blue image)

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
| `floatfin-silverblue:gts` | **Silverblue 43** | weekly | backup edition |
| `floatfin-silverblue:latest` (also `stable`) | **Silverblue 44** | daily | backup edition |

The **Silverblue backup editions** are insurance: the exact same Floatfin customizations (terminal-first tools, `float` wizard, Homebrew, distrobox, dock, cockpit/SSH/podman sockets, fox branding) baked onto **stock Fedora Silverblue**, always one Fedora release behind Bluefin — no Universal Blue base involved. If Bluefin ever disappears, run `sudo bootc switch ghcr.io/arikcnovais/floatfin-silverblue:latest` and nothing changes.

## ISO & live desktop

- **Live ISO:** trigger the **Build Live ISOs** workflow in Actions, open the latest successful run, and download the `*-live` artifact (kept **7 days**). GitHub requires a free account to download workflow artifacts — they are not public links. Boot it, then run **Install to Disk**. Secure Boot supported.
- **Offline ISO:** `./download-iso.sh floatfin gts` *(tag: `gts`, `stable` or `latest`)*. Set `IMAGE_REPO` to build from a different registry/owner.

## Day-1 commands

```bash
float                           # the wizard: easy tour → workbench → power tools
ssh <host>                      # remote shell (openssh socket-activated)
https://<host>:9090             # Cockpit admin web UI
distrobox enter fedora          # drop into a full Fedora container, share ~
distrobox enter ubuntu -- bash  # ...or any other distro
brew install <pkg>              # CLI tool, no root needed (Homebrew is preconfigured)
uu ls -la                       # Rust coreutils (GNU coreutils still installed)
procs                           # Rust ps replacement
dust                            # Rust du replacement
tldr tar                        # community man pages (tealdeer)
gamemoderun %command%           # per-game: GameMode CPU/I-O priority (Steam launch option)
MANGOHUD=1 %command%            # per-game: enable the Mangohud overlay
```

## Verify & build locally

```bash
cosign verify --key cosign.pub ghcr.io/arikcnovais/floatfin:gts
./build-image.sh recipes/floatfin-gts.yml   # recipes live in recipes/
```

`build-image.sh` uses Podman and the [BlueBuild CLI](https://blue-build.org). If `bluebuild` is not installed, the GitHub Actions workflows are the easiest path.
