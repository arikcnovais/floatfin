# Floatfin

**A polished, immutable Fedora Sway desktop.**

Floatfin is a small, opinionated layer on top of [Fedora Sway Atomic](https://fedoraproject.org/atomic-desktops/sway/). It keeps Fedora's bootc-based, image-updated system model and replaces the stock Sway session with a finished desktop: a configured Waybar, a Deepin-style dock and an application grid, working media keys, clipboard history, notifications, screenshots, a lock screen, a power menu, GTK 3 applications, full codecs, and a terminal that is useful on first login.

There is no setup wizard. A small `floatfin` command changes wallpapers, keyboard layouts, the night light and Sway settings; everything else is already configured or one ordinary Sway command away.

- **Immutable and reversible.** Updates replace the whole OS image. The previous deployment stays in the boot menu.
- **Sway, not a GNOME imitation.** Tiling, keyboard-driven, and light on resources, with a curated set of native Wayland tools.
- **One identity, Fedora's own.** Window borders and the Waybar at the top share the palette Fedora Sway already ships — slate `#2b303b`, grey-blue `#64727D`, steel `#4c7899` — instead of a second theme painted over Fedora's. The dock is the one deliberate exception: a dark, rounded slab in Deepin's style, on its own Waybar instance.
- **Ready to use.** Browser, files, editor, archives, PDF and image viewers, calculator, disk tools, scanner, password manager, media player, torrent client and network/Bluetooth front-ends are installed as RPMs.
- **Ready to work.** Codecs, fonts, containers, virtualization, Cockpit, SSH, developer tooling and a modern shell environment are part of the image.

## Channels

Floatfin tracks Fedora Sway Atomic directly. There are two channels and no editions.

| Channel | Fedora | Image | Updates | Best for |
| :--- | :--- | :--- | :--- | :--- |
| `stable` | 44 | `ghcr.io/arikcnovais/floatfin:stable` | Daily | Everyday use (recommended) |
| `latest` | 44 | `ghcr.io/arikcnovais/floatfin:latest` | Daily | Always the newest build of the Fedora 44 base |

Both channels ship the same desktop and feature set on the Fedora 44 base. `stable` is the release channel; `latest` follows every successful build. A package that has not landed in the base yet is skipped instead of failing the build.

## The desktop

Floatfin does not patch Fedora's Sway package. It layers drop-ins into `/etc/sway/config.d/`, which Fedora's `layered-include` loads after its own defaults, so a Fedora update can improve the base without erasing Floatfin's configuration. User overrides in `~/.config/sway/config.d/` still win.

### Sway

- **Super** is the modifier.
- **Super + Return** opens `foot`, **Super + d** opens the launcher (`rofi`, styled like the bar; `wofi` if rofi is absent), **Super + Shift + d** opens the `nwg-drawer` application grid.
- Fedora's layout keys keep their Fedora meaning: **Super + b** and **Super + v** split, **Super + e** toggles the split layout, **Super + s** and **Super + w** switch layout, **Super + r** enters resize mode. Floatfin's extra launchers take keys Fedora leaves free — **Super + Shift + f** opens Nemo, **Super + Shift + b** opens Firefox, **Super + t** opens Pluma.
- **Super + n** opens the notification centre, **Super + Shift + v** opens clipboard history, **Super + p** opens the power menu.
- **Super + h/j/k/l** or the arrow keys move focus; add **Shift** to move a window.
- **Super + 1…0** switches workspace, **Super + Shift + 1…0** moves a window there.
- **Super + Shift + g** removes gaps, **Super + Ctrl + g** restores them.
- Essentials are one key plus **Super**, no Shift: **Super + q** closes the window, **Super + x** exits with confirmation, **Super + Escape** locks. Fedora's **Super + Shift + q** and **Super + Shift + e** still work as aliases, and **Super + Shift + m** opens the Sway settings menu.
- **Print** saves a screenshot, **Alt + Print** (or **Shift + Print**) saves the active window, **Ctrl + Print** selects an area, **Super + Shift + s** copies an area to the clipboard.
- **Super + Shift + /** opens the full cheat sheet from inside the session.

### Changing the desktop

`floatfin sway` changes the settings that belong to you rather than to the image, and applies them immediately: `layout` (tile, splitv, tabbed, stacking, cycle), `gaps` (off, compact, default, roomy), `borders` (none, thin, normal), `smart-gaps`, `smart-borders`, `focus-follows-mouse`, `bar` (top, bottom, show, hide) and `dock` (toggle, restart, status). The same choices are in the menu on **Super + Shift + m** or the gear on the bar, and `floatfin sway doctor` checks the session, the configuration and every keybinding when something does not respond.

Values are stored in `~/.config/floatfin/sway.conf` and rendered into `~/.config/sway/config.d/`, which Fedora's `layered-include` loads after the system drop-ins, so a choice survives a reload, a logout and an image update. Layouts apply to the focused container, because in Sway a layout belongs to a container rather than to the session.

Window borders, gaps, fonts and colours are set in `30-floatfin-look.conf`. Small utilities (volume, network, Bluetooth, disk, scanner, password manager, calculator, theme editor) float in the centre of the screen; Firefox opens on workspace 2 and Nemo on workspace 3.

### Changing the keyboard

`floatfin keyboard` switches the layout for every keyboard in the session and remembers it, so ABNT2, English, Spanish or Portuguese are one command away with no Sway config edit:

```bash
floatfin keyboard set abnt2                    # Brazil, ABNT2
floatfin keyboard set us                       # English (US)
floatfin keyboard set us-intl --also abnt2     # two layouts, Alt+Shift toggles
floatfin keyboard set es --also pt             # Spanish and Portuguese
floatfin keyboard toggle                       # cycle to the next layout
floatfin keyboard swap                         # exchange primary and second
floatfin keyboard list [text]                  # every layout this system knows
floatfin keyboard show                         # settings and the active layout
```

The familiar names are resolved to what XKB calls them — ABNT2 is `br` with the `abnt2` variant, Latin American Spanish is `latam`, not a variant of `es` — and anything else is taken as an XKB layout or `layout:variant`. A second layout adds `grp:alt_shift_toggle` automatically, and `floatfin keyboard options` sets a different combination. The same choices are in the settings menu.

The choice is stored in `~/.config/floatfin/keyboard.conf` and rendered into `~/.config/sway/config.d/05-floatfin-keyboard.conf`, so it survives a reload, a logout and an image update. `--system` also runs `localectl`, which covers the Linux console, the greeter and X11 applications; without root the command says so instead of failing. `floatfin keyboard reset` removes the override and the system layout applies again.

### Night light

`floatfin night` drives `gammastep`, which uses the wlroots gamma-control protocol Sway exposes, and remembers the choice so it comes back at the next login:

```bash
floatfin night on                 # warm the screen
floatfin night off                # and `floatfin night toggle`
floatfin night set 3500           # night temperature, 1000-6500 (6500 neutral)
floatfin night warmer | cooler    # 500K at a time
floatfin night schedule -23.55 -46.63   # follow the sun at a position
floatfin night schedule off       # fixed temperature instead
floatfin night show               # settings and whether it is running
```

With a position, `floatfin night` writes `~/.config/gammastep/config.ini` (day and night temperatures, `adjustment-method=wayland`) and lets gammastep follow the sun; without one it runs a fixed temperature. Only one instance is ever started, so the gamma ramps are never fought over, and the Sway autostart reapplies the saved state on login and on reload. The same controls are in the settings menu (`floatfin tweaks`, the gear on the bar, or **Super + Shift + m**).

### The rest of the shell

- **Waybar** across the top in Fedora's stock style — flat translucent bar, 3px rule, square modules, one colour per readout — expanded with a launcher button, the notification bell, a caffeine toggle, the power profile, disk usage, keyboard-lock state, the system tray, a settings gear and a power button, alongside workspaces, window title, volume, network, Bluetooth, CPU, memory, temperature, battery and a calendar clock.
- **The dock** is a second Waybar instance, attached to the bottom edge and configured in `/etc/xdg/waybar-dock/`: a dark, translucent slab with softly squared top corners that reserves its own strip, so windows never draw underneath it. The launcher and the workspaces sit on the left, the running applications are centred through `wlr/taskbar`, and the tray, the clock, a **Trash** button that counts what is in the trash and three power actions (log out, restart, shut down) sit on the right. `floatfin sway dock toggle|restart` controls it; the Fedora bar on top is untouched.
- **nwg-drawer** as the full application grid, with search, categories, file manager and window-manager integration.
- **SwayNotificationCenter** for notifications and the control centre.
- **wlogout** for lock, logout, suspend, reboot and shutdown.
- **SDDM** for the login screen, on Fedora's own Sway greeter theme with `pexels-udatommo-34346989.jpg` as the background.
- **swaylock** with the Floatfin wallpaper and palette; **swayidle** locks after five minutes, blanks the display after ten, and locks before suspend.
- **cliphist** keeps clipboard history for text and images.
- **grim**, **slurp** and **grimshot** handle screenshots.
- **PolicyKit**, **GNOME Keyring** and the XDG autostart target are wired into the session, so authentication, secrets, the network applet and Bluetooth work without manual setup.

### Applications

Everything below is a native RPM, chosen mostly from the GTK 3 family so the desktop has one consistent look:

- **Internet:** Firefox, Transmission GTK, Blueman, NetworkManager connection editor.
- **Files and documents:** Nemo with extensions, Pluma, Engrampa, Atril, Eye of MATE, GNOME Disk Utility, GParted, Simple Scan, Seahorse.
- **Utilities:** Galculator, LXAppearance, Yad, Pavucontrol.
- **Media:** Celluloid, MPV.

GVfs backends for MTP, AFC, SMB, FUSE and cameras are included, so phones, network shares and removable media appear in Nemo. Desktop files, MIME data and XDG user directories are refreshed as part of the image.

### GTK and Qt

GTK applications use the **Deepin** theme by default: `deepin-gtk-theme` provides `/usr/share/themes/deepin-dark` and `deepin-icon-theme` provides `bloom-dark`, with Noto Sans. `files/scripts/set-default-theme.sh` picks the installed Deepin theme at build time, writes it into the dconf defaults, `/etc/gtk-3.0/settings.ini`, `/etc/gtk-4.0/settings.ini` and `/etc/floatfin/theme` (what `nwg-drawer` reads), and keeps `adw-gtk3-dark` with Papirus Dark as the fallback when a package is missing. The Deepin packages also install the light `deepin` GTK theme and the `bloom`, `bloom-classic` and `Sea` icon sets, which `lxappearance` and `gsettings` can select per user; `lxappearance` is installed for exactly that. Because GTK prefers the dconf value over `settings.ini` whenever the schema is present, the two defaults are also set in `/etc/dconf/db/local.d/00-floatfin-gtk`; without that, programs with no theme flag of their own — the Waybar dock and the application grid in particular — fall back to Adwaita and disagree with the rest of the desktop. The dock, the drawer, the notification centre, the tray and every file dialog resolve their icons through those settings, so the Deepin icons are what the whole shell shows. The drawer is started through `/usr/libexec/floatfin/drawer`, which reads the session's GTK and icon theme, so it follows the Deepin default and any per-user change instead of naming a theme itself.

Qt 6 applications run natively on Wayland through `qt6-qtwayland` and use the Adwaita decoration plugin, so their window frames do not look out of place. `QT_QPA_PLATFORM=wayland` is set for the session. There is no global `QT_QPA_PLATFORMTHEME` override.

### Terminal

`foot` is the default terminal and **fish is the login shell**. bash and zsh are installed and configured with the same environment, so switching is `chsh -s /usr/bin/zsh` and nothing else. `/etc/default/useradd` creates new accounts with fish, and existing accounts are switched once on the first boot of the image by `floatfin-set-shell.service`; a `~/.config/floatfin/keep-shell` file opts an account out.

All three shells share one prompt and one set of tools:

- **foot**, themed from `/etc/xdg/foot/foot.ini`: JetBrains Mono at 11pt, 14px padding, a beam cursor, 10,000 lines of scrollback, and copy/paste, font zoom, search and URL keys. Colours live in `[colors-dark]` and `[colors-light]` — a translucent slate background with the Floatfin 16-colour palette in the dark, paper and deep teal in the light — so the terminal follows the system appearance instead of being pinned to one. Fedora 43 was the reason this was one palette: its foot 1.24 did not know those sections. A `~/.config/foot/foot.ini` replaces it.
- **Starship**, themed from `/etc/starship.toml` in the Floatfin palette: OS, directory, git branch and status, language versions and command duration, with no emoji so it renders the same over SSH and in the console. A `~/.config/starship.toml` replaces it; `/etc/starship.toml` is only the default.
- **fish** with abbreviations, built-in autosuggestions and syntax highlighting, the `fzf` key bindings, `zoxide`, `atuin`, and the same history and shortcuts as the others.
- **bash** with appended, de-duplicated, timestamped history, history search on Up/Down, `bash-completion`, `fzf`, `zoxide` and `atuin`.
- **zsh** with `zsh-autosuggestions`, `zsh-syntax-highlighting`, case-insensitive completion with a cache, and the same Up/Down history search.
- `mkcd`, `extract`, `fzf_cd` and `fzf_edit` in all three, plus tab completion for `floatfin` itself (fish and bash).
- `zoxide`, `fzf`, `atuin`, `eza`, `bat`, `ripgrep`, `fd`, `btop`, `procs`, `dust`, `duf`, `difftastic`, `hexyl`, `pv`, `git-delta`, `tealdeer`, `just`, `hyperfine`, `tokei`, `gitui`, `onefetch`, `glow`, `helix`, `nushell`, `uv`, `ruff` and `uutils-coreutils`.
- Aliases for the modern tools, with two opt-outs:
  - `~/.config/floatfin/no-aliases` keeps the tools but drops the short names.
  - `~/.config/floatfin/no-greeting` skips the fastfetch login card.
- One fastfetch card per boot, showing the Floatfin logo, OS, kernel, hardware, network and shell.

`/etc/fastfetch/config.jsonc` is a link to the card at `/usr/share/floatfin/fastfetch.jsonc`, so plain `fastfetch` — and the `neofetch` command, which is no longer packaged and is kept as an alias — prints the Floatfin card instead of Fedora's built-in default. The logo is rendered into ANSI art at build time, so it needs no image library in fastfetch.

## Under the hood

### Media and codecs

RPM Fusion free and nonfree are enabled. The image installs `libavcodec-freeworld`, `gstreamer1-plugins-bad-freeworld`, `gstreamer1-plugins-ugly`, `gstreamer1-plugin-openh264`, the real `ffmpeg`, `mesa-va-drivers-freeworld` and `libva-intel-media-driver`. H.264/H.265, AAC, MP3 and hardware video decode work in Firefox, Celluloid, MPV and the GStreamer stack.

`libdvdcss` is not distributed by RPM Fusion and is not shipped; encrypted DVDs are out of scope.

### Fonts

Noto Sans, Serif, Mono and Emoji; Liberation; DejaVu; Roboto and Roboto Mono/Condensed; Carlito and Caladea; Adwaita; Cascadia Code NF; JetBrains Mono; Intel One Mono; Fira Code; Font Awesome; OpenSymbol; Charis and Andika.

### Integration

- FUSE 2 and 3, `fuse-overlayfs`, `sshfs` and NTFS-3G.
- `xdg-desktop-portal-wlr` for screenshots and screencasting, `xdg-desktop-portal-gtk` for file pickers.
- PipeWire and WirePlumber for audio; Pavucontrol for routing.
- NetworkManager, the network applet and Blueman.
- `gnome-keyring` for secrets and `lxqt-policykit` for authentication prompts.

### Admin and development

- SSH server (socket-activated), `ansible-core`, `gh`, `git`, `git-lfs`, `jq`, `yq`, `ShellCheck`.
- Diagnostics: `btop`, `htop`, `iotop-c`, `iperf3`, `lsof`, `mtr`, `ncdu`, `nmap`, `socat`, `strace`, `sysstat`, `tcpdump`, `tmux`, `tree`, `whois`.
- Storage health: `smartmontools`; archives: `rsync`, `zip`, `unzip`, 7-Zip.
- Containers: Podman, Buildah, Skopeo, `podman-compose` and Distrobox.
- Web development: Node.js, npm, `python3-pip`.
- Virtualization: libvirt, virt-manager, QEMU/KVM, OVMF and `swtpm`.
- Cockpit at `https://<host>:9090` with machines, network, OSTree, Podman, SELinux, storage and file pages.
- Gaming: Steam, GameMode, Gamescope, MangoHud (including 32-bit), Vulkan tools, GOverlay and ProtonUp-Qt as first-boot Flatpaks.

### Homebrew

Homebrew arrives the way it does on Bluefin and Bazzite: through Universal Blue's brew setup, wrapped as a BlueBuild module. A pre-built Homebrew is baked into the image under `/usr/share/homebrew`, and `brew-setup.service` copies it to `/home/linuxbrew` on first boot, so the image itself stays read-only and nothing is written to a home directory at build time. `brew-update.timer` and `brew-upgrade.timer` keep the repository and formulae current once a day.

Homebrew is added to `PATH` for interactive, non-root shells only, so a formula can never shadow a system tool for scripts, systemd units or the session. nofile limits are raised (I/O-heavy formulae otherwise hit "too many open files") and Homebrew analytics are off.

Formulae cannot be installed at build time, so the image carries a Brewfile of CLI extras that do not duplicate the RPM set — `age`, `dysk`, `imagemagick`, `mise`, `pandoc`, `rclone` and `yt-dlp`:

```bash
brew bundle --file /usr/share/floatfin/homebrew/floatfin-cli.Brewfile
```

### Universal Blue extras

A few pieces of Universal Blue's stack that Floatfin does not already have:

- `ublue-os-udev-rules` adds udev rules for game controllers (8BitDo, DualSense, Switch Pro and similar), Sunshine streaming and Framework input modules on top of Fedora's.
- `ublue-os-libvirt-workarounds` adds the libvirt users, tmpfiles and boot-time fixup service that virtual machines need on an immutable image.
- `flatpak-appstream-refresh.service` refreshes Flatpak remote metadata before updates and skips metered connections.

The two packages come from the `ublue-os/packages` COPR and Starship from the `atim/starship` COPR — the only third-party repositories here besides RPM Fusion. Left out on purpose: `uupd` (it would replace `rpm-ostreed-automatic.timer` and the Flatpak update timer), `ujust` (Floatfin has no meta-CLI), and Universal Blue's fastfetch, MOTD, wallpaper and theming helpers, which would duplicate Floatfin's own.

### Wallpapers

The wallpaper collection lives in `/usr/share/backgrounds/floatfin/`: 47 files, four photographs from Pexels, 42 from Wallhaven and the El Capitan wallpaper. The default is `/usr/share/backgrounds/floatfin/pexels-costa-18483100.jpg`; Sway and swaylock both read that path, and the greeter uses `pexels-udatommo-34346989.jpg`. The project logo is Tux, shipped separately in `branding/`.

`floatfin wallpaper` changes it without editing any config, and the settings menu (`floatfin tweaks`, the gear on the bar, or **Super + Shift + m**) lists the same collection under **Wallpaper**:

```bash
floatfin wallpaper list        # everything shipped in the image
floatfin wallpaper next        # next wallpaper
floatfin wallpaper random      # surprise me
floatfin wallpaper set pexels-costa-18483100.jpg
floatfin wallpaper pick        # choose a folder, then an image inside it
floatfin wallpaper pictures    # choose an image from the XDG pictures folder
floatfin wallpaper desktop     # choose an image from the XDG desktop folder
floatfin wallpaper default     # back to pexels-costa-18483100.jpg
```

`pick`, `pictures` and `desktop` browse the filesystem instead of the shipped collection: they search the chosen folder **and every subfolder under it** for images, then ask the launcher (rofi, or wofi) which one to use. `pick` with no argument first offers the pictures folder, the desktop folder, the home directory and each folder directly under Pictures; `pick <dir>` skips straight to that folder. Without a launcher they print the images they found, so the choice can be made with `floatfin wallpaper set <path>`. Any chosen image, wherever it lives, is remembered in `~/.config/floatfin/wallpaper` and reapplied on login.

Changes are saved in `~/.config/floatfin/wallpaper` and reapplied on login, so a choice survives a reboot. The command only drives `swaymsg output '*' bg …`; there is no daemon and no second package manager.

### Service policy

The image enables SSH, Podman, Cockpit, automatic image updates, Flatpak system updates, `fstrim` and Bluetooth. It disables `NetworkManager-wait-online`, Docker, Tailscale and Fedora services that add no value on an immutable desktop (ABRT, `cups-browsed`, DNF metadata refresh, `rhsmcertd`, `switcheroo-control`, `tuned`). Every unit is checked before it is enabled or disabled, so a renamed unit cannot break a build.

## Install

From an existing Fedora Atomic or bootc system:

```bash
sudo bootc switch ghcr.io/arikcnovais/floatfin:stable
systemctl reboot
```

Replace `stable` with `latest` if you prefer. Your home directory and personal files are untouched. The previous deployment remains available in the boot menu, so `sudo bootc rollback` (or picking it at boot) takes you back.

### Live ISO

The **Build Live ISOs** GitHub Actions workflow produces two ISOs, one per channel: `floatfin-stable-live-amd64.iso` and `floatfin-latest-live-amd64.iso`, each with a SHA-256 checksum. Download the artifact from the latest successful run, verify it, and write it to a USB stick with Ventoy, Rufus or balenaEtcher.

The installer is Fedora's Anaconda live installer. It installs the Floatfin container image with `ostreecontainer`, keeps automatic partitioning simple by default, and offers the usual storage, user and network spokes.

To build an ISO locally from a published image:

```bash
./download-iso.sh stable
```

This uses `build-container-installer`. The supported release path is the titanoboa workflow in `.github/workflows/build-iso.yml`.

## Apply to an existing Fedora Sway

The image is not the only way to get this desktop. `apply-to-fedora-sway.sh` gives a classic (dnf, non-atomic) Fedora Sway installation the same packages and the same configuration:

```bash
sudo ./apply-to-fedora-sway.sh            # packages, configuration and post-install
sudo ./apply-to-fedora-sway.sh packages   # RPM package groups only
sudo ./apply-to-fedora-sway.sh files      # configuration payload only
sudo ./apply-to-fedora-sway.sh post       # services, shells, caches, validation
```

It installs the package groups from `recipes/features/*.yml`, copies `files/system/` into `/etc` and `/usr`, installs the wallpapers, compiles the dconf defaults, writes the shell integration, makes fish the login shell, applies the service policy and validates the merged Sway configuration with `files/scripts/check-sway-config.sh`. Every stage is idempotent, and every file it replaces is backed up to `/var/backups/floatfin-<timestamp>/`; the run is logged to `/var/log/floatfin-apply.log`.

Left out on purpose: branding, `usr/share/pixmaps`, the plymouth watermark and the identity scripts (`set-os-release.sh`, `render-fastfetch-logo.sh`), so the installed system keeps its Fedora identity; and the Homebrew module and first-boot Flatpaks, which are part of the image build rather than the desktop. RPM Fusion free and nonfree are enabled automatically when they are missing, since the codec and Steam packages come from there, and Fedora's `tuned-ppd` stands in for `power-profiles-daemon`, which it conflicts with.

## Build

```bash
./build-image.sh recipes/floatfin-stable.yml
```

The default is `recipes/floatfin-stable.yml`. `build-image.sh` uses Podman and the [BlueBuild CLI](https://blue-build.org); it does not need `sudo` when your user can run rootless Podman. Set `BUILD_DRIVER=docker` to use Docker instead.

Recipes:

- `recipes/floatfin-stable.yml` — Fedora 44, `stable`
- `recipes/floatfin-latest.yml` — Fedora 44, `latest`

Both include `recipes/features/floatfin.yml`. The features are split by concern: `sway-desktop`, `desktop-apps`, `codecs`, `fonts`, `terminal`, `devops`, `integration`, `virtualization`, `gaming`, `universal-blue`, `brew`, `cockpit`, `system-files` and `overrides`.

Verify a signed image:

```bash
cosign verify --key cosign.pub ghcr.io/arikcnovais/floatfin:stable
```

CI validates every recipe in `.github/workflows/validate-recipes.yml`. Because `schema.blue-build.org` is occasionally unreachable, the image workflows skip schema validation and rely on that separate job; a schema outage does not block a build.

## Project layout

```text
recipes/                  BlueBuild recipes, one per channel
recipes/features/         Feature modules shared by all channels
files/scripts/            Build-time scripts (identity, cleanup, service policy)
files/system/             Files copied into the image at /
  etc/sway/config.d/      Floatfin Sway drop-ins
  etc/xdg/waybar/         Fedora bar layout and theme
  etc/xdg/waybar-dock/    The dock: second Waybar instance, Deepin-style
  etc/xdg/foot/           foot terminal configuration
  etc/xdg/swaylock/       Lock screen theme
  etc/wlogout/            Power menu layout and theme
  etc/gtk-3.0, gtk-4.0/   System GTK defaults (Deepin dark theme)
  etc/profile.d/          Shell environment, aliases and login card
  etc/fish/, etc/zsh/     fish and zsh integration
  etc/starship.toml       The prompt shared by bash, zsh and fish
  etc/fastfetch/          Link that makes the Floatfin card the default
  usr/share/fish/         fish functions and floatfin completions
  usr/share/applications/ Trash entry used by the dock button
  usr/libexec/floatfin/    Dock, drawer, settings menu, shell default, bar toggle
  usr/share/floatfin/      Fastfetch, keybind cheatsheet, drawer assets, Brewfile
  usr/bin/floatfin         Wallpaper, keyboard and Sway CLI
  usr/share/backgrounds/  Wallpapers, default is pexels-costa-18483100.jpg
branding/                 Logo source (Tux), the source for the pixmap and watermark
installer/                Live ISO payload build and Anaconda hooks
website/                  Static project page
```

## Design notes

- **Fedora first.** Floatfin depends only on Fedora Sway Atomic, Fedora repositories, RPM Fusion, the `ublue-os/packages` COPR (two device and virtualization packages) and the `atim/starship` COPR, because Starship is not packaged in Fedora and the prompt is shared by all three shells. It does not rebase on Bluefin, Bazzite, Silverblue or Budgie.
- **No custom meta-CLI.** System operations use `bootc`, `rpm-ostree`, `systemctl` and `swaymsg`. Floatfin adds one command with three jobs: `floatfin wallpaper` wraps `swaymsg output '*' bg` and remembers the choice, `floatfin keyboard` writes an XKB layout drop-in and applies it, and `floatfin sway` writes desktop settings into `~/.config/sway/config.d/` and reloads. The previous Floatfin `float` meta-command and its shell switcher stay gone; changing shells is `chsh`.
- **Config over patching.** Sway is extended with drop-ins and `layered-include`; Fedora's package stays intact.
- **One palette, Fedora's, on the bar; Deepin's on the windows and the dock.** The Waybar bar keeps Fedora's palette — slate `#2b303b`, grey-blue `#64727D`, steel `#4c7899`, the stock colours for CPU, memory, disk, audio and temperature, and urgency red `#eb4d4b` — while GTK applications use the Deepin dark theme and the bloom-dark icons, and the dock borrows Deepin 15's shape: a rounded translucent slab, white icons, a soft highlight on the active window.

## Credits

Floatfin stands on the work of the Fedora Project, the Fedora Sway SIG, the Sway and wlroots communities, nwg-piotr's nwg-shell tools, Alexays' Waybar, and the BlueBuild project. The live ISO build follows the titanoboa and Universal Blue installer approach.

Floatfin is an unofficial personal project. It is not affiliated with or endorsed by the Fedora Project.
