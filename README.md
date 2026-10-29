# floatfin &nbsp; [![bluebuild build badge](https://github.com/arikcnovais/floatfin/actions/workflows/build-daily.yml/badge.svg)](https://github.com/arikcnovais/floatfin/actions/workflows/build-daily.yml)

<p align="center"><img src="branding/fox.png" alt="Floatfin, the fox" width="320"></p>

Floatfin is a Linux desktop that is ready to use from the first login. It is built on Fedora Atomic (an immutable version of Fedora), so updates replace the whole system at once instead of changing files one by one. That makes the system stable, easy to roll back, and hard to break.

It is made for people who manage servers, write code, use the terminal, or play games, and who would rather start working than spend the first week installing tools.

## What you get

- **A finished desktop.** Sky Shell is Floatfin's ready-made GNOME setup. The useful extensions are already installed, enabled, and configured for every user.
- **A desktop you can change from the terminal.** `float sky` switches curated looks, wallpapers, accent colors, light or dark mode, and a focus mode that silences notifications.
- **A terminal that is ready.** bash, zsh and fish get the same environment, aliases, Starship prompt, zoxide, atuin, fzf, completions for `float`, the fox fastfetch login banner, and Fira Code. `float shell` switches the login shell when you want to; `float fetch` replays the banner.
- **GTK and Qt in step.** Qt 6 apps run natively on Wayland with Adwaita-style window decorations, read the same fonts and icon theme as GTK apps, and use the desktop's portal for file dialogs.
- **FUSE built in.** FUSE 2 and 3, fuse-overlayfs, sshfs, NTFS support and AppImage runtimes are included. `float fuse mount user@host:/path` mounts a remote directory.
- **Remote access from day one.** Cockpit, a web-based admin panel, runs at `https://<host>:9090`. SSH starts only when you need it, and the usual diagnostic tools are installed.
- **A development workbench.** VS Code, Docker, Podman, distrobox, Homebrew, libvirt, and a set of fast Rust command-line tools are included.
- **Gaming support.** Steam, GameMode, Gamescope, MangoHud, and the Vulkan tools are ready to go.
- **Media that plays.** The Silverblue, Budgie and MacBook editions enable RPM Fusion and install the full codec set: H.264/H.265, AAC, MP3, hardware video decode and the real `ffmpeg`.
- **A lean system.** Extra games, media apps, Bluetooth, remote desktop, and other background services are removed or disabled by default.
- **Wallpapers that follow the day.** A hand-picked set includes dynamic wallpapers that shift between day and night.
- **A MacBook edition.** The Budgie desktop with the Broadcom `wl` Wi-Fi module built for the image kernel, S3 suspend and thermal support for 2012-2017 MacBooks.

## Sky Shell

Sky Shell is the name of Floatfin's desktop. It starts with normal GNOME (the desktop environment) and adds a curated set of extensions so it feels finished:

- **Dash to Dock** puts a clean dock on the bottom edge.
- **Blur my Shell** adds polish to the panel and overview.
- **Clipboard History** remembers what you copy. Press `Super+Shift+V` to open it.
- **Tiling Shell** adds window snap layouts and keyboard tiling.
- **Just Perfection** lets you trim or restore parts of the desktop without editing settings by hand.
- **Space Bar** shows your workspaces.
- **Alphabetical App Grid** keeps apps in a predictable order.
- **Caffeine**, **Weather or Not**, and **Accent Icons** add small, useful touches.

The desktop also ships with sensible defaults: login goes straight to the desktop, animations are off, workspaces are numbered, tiled windows get a small gap, night light runs from 21:00 to 07:00, and the quick-settings grid is trimmed for small screens.

Every setting can still be changed in each extension's own settings. Every image build also checks that the enabled extensions support the GNOME version in that build, so a Fedora update fails early instead of shipping a broken desktop.

### Sky Shell from the terminal

`float sky` is a small control panel for the desktop. It knows the wallpapers that Floatfin ships, so it can change the whole look in one step:

```bash
float sky                    # wallpaper, accent, theme, dock, focus mode
float sky list               # curated presets
float sky set adventure      # wallpaper + accent + light/dark together
float sky wallpaper tree     # any shipped wallpaper, dynamic ones included
float sky accent purple      # GNOME accent color
float sky dark               # or float sky light
float sky random             # random wallpaper with a matching accent
float sky focus on           # silence notifications, keep the dock out of the way
float sky reset              # back to this edition's default look
```

Presets are `floating` (the default), `outset`, `tree`, `adventure`, `firewatch`, and `anime`. The command only writes user settings, so it works on every edition and is not undone by an image update.

### The rest of the `float` command

The same wizard also covers the parts people usually work out from a forum post:

```bash
float shell                    # current/login shell, prompt, plugins, aliases
float shell set zsh            # make bash, zsh or fish the login shell
float shell aliases off        # keep the tools, drop the short names (on to restore)
float integration              # GTK, Qt, portals and FUSE at a glance
float fuse mount user@host:/srv ~/mnt/host
float budgie dark              # Budgie theme, icons and session status
float update                   # stage the next image, then offer a reboot
float version                  # CLI, image, desktop and shell
```

`float doctor` now also checks the shell layer, Qt Wayland, the portal service, FUSE, and the Budgie desktop packages.

## Desktop integration

Fedora retired QGnomePlatform and Adwaita-Qt, so Floatfin does not force a Qt theme through environment variables. Instead:

- Qt 6 apps use the Wayland platform natively, and `qt6-qtwayland-adwaita-decoration` gives their windows the same frame as GTK apps.
- Qt reads the GTK font, icon theme and colour scheme from GSettings, so Papirus icons and Pocillo (Budgie) or Adwaita (GNOME) carry over without extra configuration.
- `xdg-desktop-portal-gtk` is the file-picker backend on Budgie, and the GNOME editions add `xdg-desktop-portal-gnome` on top.
- FUSE 2 and 3, fuse-overlayfs, sshfs, NTFS-3G and AppImage runtimes are installed on every edition. `float fuse status` shows what works.

`float integration qt` explains the optional per-application `QT_QPA_PLATFORMTHEME=qt6ct` experiment if you want it; it is deliberately not set globally.

## Wallpapers

Floatfin ships a hand-picked wallpaper set and removes the stock wallpapers. The collection includes four dynamic wallpapers that change through the day:

- **Outset Islands** — day and night.
- **Tree of Life** — light and night.
- **Floating Continent** — light and night.
- **Adventure Time** — sunrise and daytime.

Floating Continent is the default on Floatfin and Floatfin Silverblue. Tree of Life is the default on Floatite.

The default look pairs Floating Continent with a purple accent. Floatite pairs Tree of Life with a green accent. `float sky reset` returns to the default for the edition you are running.

To choose another wallpaper, open **Settings → Appearance → Wallpaper**. Dynamic wallpapers show a small timer icon next to their name. On the Budgie edition the picker lists the static images only, because Budgie would render a dynamic XML as a black screen.

## Choose an edition

| Tag | Built on | Best for | Updates |
| :--- | :--- | :--- | :--- |
| `floatfin:gts` | Bluefin GTS | Work and production machines | Weekly |
| `floatfin:stable` | Bluefin Stable | Everyday use | Weekly |
| `floatfin:latest` | Bluefin Latest | Trying the newest features | Daily |
| `floatite:latest` | Bazzite DX GNOME | Gaming and handhelds | Daily |
| `floatfin:latency` | Bluefin Latest | Testing latency improvements | Daily |
| `floatfin-silverblue:gts` | Silverblue 43 | A backup edition | Weekly |
| `floatfin-silverblue:latest` (also `stable`) | Silverblue 44 | A backup edition | Daily |
| `floatfin:budgie` | Budgie Atomic 44 | Experimental Budgie edition | Weekly |
| `floatfin:macbook` | Budgie Atomic 44 | MacBook 2012-2017 | Weekly |

**GTS** means a slower, more tested release. **Latest** means newer features with a faster update cycle.

The Silverblue editions are the backup plan. They include the same terminal tools, shell integration, Sky Shell, Homebrew, distrobox, Cockpit, SSH setup and RPM Fusion codecs on stock Fedora Silverblue, one release behind and without a Universal Blue base.

The Budgie edition is experimental and is planned to become the primary desktop later. It keeps Floatfin's branding, terminal tooling, optimization pass, wallpapers and `float` command, but it does not include Sky Shell or the GNOME Shell extensions: Budgie is its own desktop. Budgie 10.10 is Wayland-only, so the edition adds Qt Wayland support for Konsole/Dolphin/Kate, the GTK portal for file pickers, `budgie-desktop-view` icons, the `gtklock` screen locker, and RPM Fusion codecs. Because Budgie cannot render GNOME's slideshow wallpapers, it ships the static half of each dynamic pair, and `float sky` picks that image automatically.

### MacBook edition

`floatfin:macbook` is the Budgie edition with hardware support for Apple MacBooks from 2012 to 2017. It builds Broadcom's out-of-tree `wl` Wi-Fi driver for the exact kernel in the image (covering the BCM4331/BCM4360/BCM4352 cards; the newer BCM43602/BCM4350 are handled by the in-kernel brcmfmac driver), uses S3 suspend (`mem_sleep_default=deep`), and enables thermal and sensor tooling.

The `wl` module is not signed by Fedora. With Secure Boot enabled the module will not load; turn Secure Boot off in the Mac's firmware, or sign the module and enrol the key with MOK yourself. The FaceTime HD camera (out-of-tree `facetimehd`) and T2 Macs (2018 and newer) are not supported by this edition.

## Install

Start from any Fedora Atomic or Universal Blue system. Replace `latest` with the tag you want:

```bash
sudo bootc switch ghcr.io/arikcnovais/floatfin:latest --enforce-container-sigpolicy
systemctl reboot
```

This changes the system image without erasing your home folder or personal files.

## First things to try

```bash
float                           # the guided tour
float doctor                    # check the health of the system
float status                    # see the image, updates, and failed services
float sky                       # Sky Shell: wallpaper, accent, focus mode
float fetch                     # the fox fastfetch banner (same config as login)
float shell                     # shells, prompt, plugins and aliases
float integration               # GTK, Qt, portals and FUSE
float fuse status               # userspace filesystems and rootless containers
distrobox enter fedora          # open a Fedora container that shares your home
brew install <package>          # install command-line tools without root
procs                           # a friendlier ps
dust                            # a friendlier du
tldr tar                        # short, practical examples for commands
gamemoderun %command%           # Steam launch option for gaming
MANGOHUD=1 %command%            # Steam launch option for a performance overlay
```

## Live ISO

You can download a live ISO from the **Actions** tab on GitHub:

1. Open the **Build Live ISOs** workflow.
2. Open the latest successful run.
3. Download the `*-live` file from the run's artifacts.

The workflow builds three live ISOs from the published images: the Bluefin-based `floatfin:stable`, the Budgie edition (`floatfin:budgie`), and the MacBook edition (`floatfin:macbook`). Download the artifact matching the edition you want.

The file is kept for 7 days, and GitHub requires a free account to download workflow artifacts. Boot the ISO and choose **Install to Disk**. Secure Boot is supported on the GNOME and Budgie editions; the MacBook edition installs an unsigned `wl` module, so Secure Boot must be off after installation. The MacBook live ISO itself has no Broadcom Wi-Fi (the live kernel differs from the installed image), so install over wired/USB networking and reboot into the installed system for Wi-Fi.

To build an ISO on your own machine:

```bash
./download-iso.sh floatfin gts
```

You can use `gts`, `stable`, or `latest` as the tag. Rebase to `ghcr.io/arikcnovais/floatfin:macbook` for the MacBook edition.

## Build and verify

```bash
./build-image.sh recipes/floatfin-gts.yml
cosign verify --key cosign.pub ghcr.io/arikcnovais/floatfin:gts
```

`build-image.sh` uses Podman and the [BlueBuild CLI](https://blue-build.org). If you do not have BlueBuild installed, the GitHub Actions workflows are the easiest way to build.

BlueBuild downloads recipe schemas from `schema.blue-build.org` before it builds. If that host is unreachable, retry the build. For a single local build you can skip validation with `BB_SKIP_VALIDATION=1 ./build-image.sh recipes/floatfin-gts.yml`. CI validates the recipes in a separate workflow with retries, so an upstream schema outage does not block image builds.

Every build finishes with `float-check-extensions`. It verifies that the enabled GNOME extensions support the GNOME version in that image. If an update would break the desktop, the build fails before the tag is published.

## Low latency (optional)

`floatfin:latency` is a separate test image for people who care about input and frame delay. It changes kernel settings to favour responsiveness, turns off some debugging features, uses the `latency-performance` power profile, and adds compressed RAM (zram with lz4) for low-memory machines.

There are no published before-and-after numbers yet. Use `float latency` to test on your own hardware. It records scheduling latency with cyclictest, boot time with `systemd-analyze`, and the MangoHud setup for games.

The CachyOS kernel (a custom Linux kernel), `ananicy-cpp` (automatic program priority), and the `scx` schedulers (which decide what runs next) are not included. They need packaging, Secure Boot guidance, and real measurements before they can ship.
