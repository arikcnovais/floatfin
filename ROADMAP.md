# Roadmap

Floatfin is a small layer on Fedora Sway Atomic. The plan is deliberately narrow: keep the base current, keep the desktop coherent, and avoid inventing a second package manager, a custom CLI or a parallel desktop stack.

This page is a plan, not a promise. Fedora release dates, package availability and real-hardware testing can change the order.

## Principles

- **Fedora is the base.** Every channel is built from `quay.io/fedora-ostree-desktops/sway-atomic` and Fedora repositories. Two third-party repositories are used: RPM Fusion, for codecs, Steam and hardware video decode, and `atim/starship`, because Starship is not packaged in Fedora and one prompt is shared by bash, zsh and fish.
- **Two channels, one desktop.** `stable` and `latest` share the Fedora 44 base, and a feature that works on one channel should work on both.
- **No custom meta-command.** System work belongs to `bootc`, `rpm-ostree`, `systemctl`, `swaymsg` and the desktop applications themselves. `floatfin` is the one exception and stays narrow: `wallpaper` wraps `swaymsg output '*' bg`, `keyboard` writes an XKB layout drop-in, `sway` writes desktop settings. It is not a package manager and does not switch shells.
- **Configure, do not fork.** Sway, Waybar, foot and the rest are stock Fedora packages, extended through `/etc` drop-ins and XDG configuration.
- **Measure before claiming.** Performance or memory improvements need numbers from real hardware.

## Done

### Channels and builds

- Retired the Budgie, Floatite, Silverblue, MacBook and latency editions, and every recipe, feature, script and asset that belonged only to them.
- Two recipes share one feature set:
  - `floatfin-stable.yml` → Fedora 44, daily.
  - `floatfin-latest.yml` → Fedora 44, daily.
- `set-os-release.sh` derives the channel from the Fedora version, so moving a channel to a new Fedora release needs no recipe rewrite.
- Image signing, cosign verification, the daily workflow and the two-ISO matrix are wired up.

### Sway desktop

- Eight drop-ins in `/etc/sway/config.d/` cover variables, input, window rules, look, keybindings, autostart, the bar and idle/lock.
- The keymap is a superset of Fedora's: every Fedora default keeps its Fedora meaning, and Floatfin adds launchers, clipboard history, screenshots, multi-output movement, gaps and a power menu on keys Fedora leaves free. Closing a window, exiting the session and locking the screen need no Shift, and a resize mode with a Waybar mode indicator is part of it.
- Waybar keeps Fedora's stock layout and stylesheet — flat bar, square modules, one colour per readout — expanded with a launcher, notifications, caffeine, power profile, disk, keyboard state, settings and power buttons.
- The dock is a second Waybar instance in `/etc/xdg/waybar-dock/`, styled after Deepin 15 and attached to the bottom edge: a translucent slab that reserves its strip, launcher and workspaces left, `wlr/taskbar` centred, tray, clock, a trash button with a live count and log out/restart/shut down on the right. The Fedora bar keeps its own config and stylesheet. `floatfin sway dock toggle|restart` controls it. nwg-drawer uses a matching stylesheet, opens Nemo or the current window manager, and takes its GTK and icon theme from the session.
- `floatfin sway` configures the desktop at runtime — layout, gaps, borders, smart gaps and borders, focus-follows-mouse, bar position and the dock — and persists each choice in `~/.config/sway/config.d/`, with a menu on Super + Shift + m and a `doctor` that checks every binding.
- `floatfin keyboard` changes the layout for every keyboard and remembers it: ABNT2 to English and back, Spanish to Portuguese and back, `--also` for a second layout with a toggle key, `--system` for the console and greeter, and the same choices in the settings menu.
- A build-time check validates the layered Sway configuration, resolves every keybinding `exec` against the image, and parses the Waybar JSONC, so a broken binding fails the build instead of shipping.
- SwayNotificationCenter, wlogout, swaylock, swayidle, cliphist, grim/slurp/grimshot, PolicyKit and GNOME Keyring are part of the session.
- The launcher is rofi, styled from `/usr/share/rofi/themes/floatfin.rasi` in the Waybar palette, with a wofi stylesheet in `/etc/xdg/wofi/` as the fallback; one wrapper (`/usr/libexec/floatfin/menu`) serves `Super + d`, the bar's launcher button and clipboard history.
- The full keybinding list ships at `/usr/share/floatfin/keybinds.txt` and opens with `Super + Shift + /`.

### Applications and integration

- GTK 3 application set: Nemo, Pluma, Engrampa, Atril, Eye of MATE, Galculator, GParted, GNOME Disk Utility, Simple Scan, Seahorse, LXAppearance, Yad, Pavucontrol, Blueman, NetworkManager connection editor, Transmission GTK and Celluloid.
- Deepin dark GTK theme and bloom-dark icons as the desktop default, applied at build time to the dconf defaults, both `settings.ini` files and `/etc/floatfin/theme`, with Adwaita/Papirus as the fallback; the Deepin light theme and the other bloom/Sea icon sets stay selectable per user through `lxappearance` and `gsettings`.
- Noto Sans, matching GTK 3 and GTK 4 settings, and `lxappearance` for per-user changes.
- Night light through `gammastep`: `floatfin night on|off|toggle|set|warmer|cooler|schedule` saves the choice, writes gammastep's config for a position, keeps a single instance, and reapplies it from the Sway autostart. The same controls are in the settings menu (`floatfin tweaks`).
- Qt 6 on Wayland with the Adwaita decoration plugin, and portals for file dialogs, screenshots and screencasting.
- FUSE 2 and 3, `fuse-overlayfs`, `sshfs` and NTFS-3G.
- RPM Fusion codecs with a build-time check that fails if a required codec package is missing.
- Fonts, terminal tooling and one shared shell environment for bash, zsh and fish: fish as the login shell (`/etc/default/useradd` plus a first-boot unit for existing accounts, with a per-user opt-out), a Starship prompt in `/etc/starship.toml` for all three, zsh autosuggestions and syntax highlighting, bash history search and completion, fish functions and completions, and `/etc/fastfetch/config.jsonc` making the Floatfin card the default for plain `fastfetch`.
- SSH, Cockpit, Podman/Buildah/Skopeo, Distrobox, libvirt/virt-manager, Steam, GameMode, Gamescope and MangoHud.
- A conservative service policy that enables what Floatfin needs and disables noisy or irrelevant Fedora units, guarded by unit-existence checks.
- Homebrew through Universal Blue's brew module: baked into the image, set up on first boot, added to `PATH` for interactive shells only, updated daily, with a Brewfile of CLI extras at `/usr/share/floatfin/homebrew/floatfin-cli.Brewfile`.
- Universal Blue extras that were missing: `ublue-os-udev-rules` (controllers, Sunshine, Framework), `ublue-os-libvirt-workarounds` (VMs on an immutable image), and `flatpak-appstream-refresh.service` (metadata refresh that skips metered links). Their `uupd`, `ujust` and branding helpers stay out — those would replace Floatfin's own.

### Branding

- `/usr/share/backgrounds/floatfin/pexels-costa-18483100.jpg` is the default desktop wallpaper used by Sway and swaylock; the rest of the 47-file collection is Pexels photographs, Wallhaven wallpapers and the El Capitan wallpaper.
- The SDDM greeter runs Fedora's Sway theme with `pexels-udatommo-34346989.jpg` as its background, set at build time in the theme's `theme.conf`.
- The Plymouth watermark, fastfetch card, OS identity, installer labels and website all use the Floatfin name.
- `branding/floatfin-tux.png` is the single logo source, copied into `/usr/share/pixmaps/floatfin.png`, the Plymouth spinner watermark, the fastfetch ANSI card and the website assets.
- `floatfin wallpaper` lists, sets, cycles, randomises and restores the shipped wallpapers, and survives login. The same list is in the settings menu, under **Wallpaper**.
- The installer builds `Floatfin-Live` and `Floatfin-Latest-Live` ISOs.

## Next

### Validate on real hardware

- Boot each live ISO in UEFI mode, install to disk, and confirm the installed system reaches Sway, Waybar and the dock.
- Test hybrid graphics, external displays, HiDPI scaling, touchpads, suspend/resume and Bluetooth audio.
- Confirm that `bootc switch`, `bootc upgrade` and `bootc rollback` preserve `/etc` and home, and that the previous deployment remains bootable.
- Check the installer with plain partitions, LVM and Btrfs, and with an existing Windows dual-boot.

### Desktop polish

- Add a first-login “welcome” action that points at the cheat sheet and the wallpaper directory without becoming a wizard. A static `.desktop` file or a one-line notification is enough.
- Check the dock's taskbar and tray icons against the Bloom and Papirus themes on each channel.
- Give the lock screen and power menu a final pass with the new wallpaper art.
- Add per-output scale examples to the documentation for 1080p, 1440p and 4K displays.

### Branding

- The website uses the Tux mark for its header, its favicon (64×64) and its social preview (1200×630), and shows every wallpaper that ships in the image.

### Packaging

- Audit every feature for packages that exist on Fedora 43 and 44. `skip-unavailable` keeps the older channel building, but silently dropped packages should be documented or replaced.
- Re-check RPM Fusion package names after each Fedora release, especially `libavcodec-freeworld`, `mesa-va-drivers-freeworld` and `steam`.
- Confirm that `libva-intel-media-driver` is the right choice for current Intel GPUs and document the AMD equivalent.
- Evaluate `xdg-desktop-portal-gnome` against `-gtk` and `-wlr` for screen sharing in Firefox and Chromium.

### Fedora 45 and beyond

- Move `stable` and `latest` to Fedora 45 only after the base has settled. The channel names stay the same; the base versions move.
- Re-check package renames, systemd unit names and Sway defaults before each move.
- Rebuild and boot every ISO after the move, then re-run `cosign verify` against a freshly published image.

## Known gaps

- The wallpapers ship as supplied; artwork credits belong with the images.
- The desktop has not yet been tested on physical hardware across all three channels.
- The live ISO inherits the titanoboa installer. Secure Boot enrollment of a custom key is not part of Floatfin, because the image does not build out-of-tree kernel modules; Fedora's signed kernel and shim are used as-is.
- `download-iso.sh` depends on the archived `build-container-installer` image. The supported release path is the titanoboa workflow.
- Encrypted DVDs are not supported (`libdvdcss` is not distributed by RPM Fusion).
- Sway uses static wallpapers. The dynamic day/night XML files ship for compatibility but are not driven by the Sway session.
- The website download card depends on GitHub Actions artifacts, which expire after seven days.
- There is no automated test that boots an image. Build and syntax validation run in CI; runtime testing is manual.
