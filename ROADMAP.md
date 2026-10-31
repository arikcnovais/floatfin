# Roadmap

Floatfin is a small layer on Fedora Sway Atomic. The plan is to keep the base current, keep the desktop working, and avoid adding a second package manager or a parallel desktop stack.

This is a plan, not a promise. Fedora release dates, package availability and hardware testing can change the order.

## Rules

- Fedora is the base. Every channel is built from `quay.io/fedora-ostree-desktops/sway-atomic` and Fedora repositories. RPM Fusion provides codecs, Steam and hardware video decode. The `atim/starship` COPR provides Starship, because Fedora does not package it and all three shells share one prompt.
- Two channels, one desktop. `stable` and `latest` use the same Fedora 44 base, and a feature that works on one should work on both.
- No custom meta-command. System work belongs to `bootc`, `rpm-ostree`, `systemctl`, `swaymsg` and the applications themselves. `floatfin` is the exception and stays small: it changes the wallpaper, keyboard, night light and Sway settings.
- Configure, do not fork. Sway, Waybar, foot and the rest are stock Fedora packages, extended through `/etc` drop-ins and XDG configuration.
- Measure before claiming performance is better.

## Done

### Channels and builds

- Removed the Budgie, Floatite, Silverblue, MacBook and latency editions, and the files that only belonged to them.
- Two recipes share one feature set:
  - `floatfin-stable.yml`: Fedora 44, daily.
  - `floatfin-latest.yml`: Fedora 44, daily.
- `set-os-release.sh` derives the channel from the Fedora version.
- Image signing, cosign verification, the daily workflow and the two-ISO matrix are set up.

### Sway desktop

- Eight drop-ins in `/etc/sway/config.d/` cover variables, input, window rules, look, keybindings, autostart, the bar and idle/lock.
- The keymap is a superset of Fedora's. Fedora defaults keep their meaning, and Floatfin adds launchers, clipboard history, screenshots, multi-output movement, gaps and a power menu on free keys.
- Waybar keeps Fedora's layout and stylesheet, with extra modules for the launcher, notifications, caffeine, power profile, disk, keyboard state, settings and power.
- The dock is a second Waybar instance in `/etc/xdg/waybar-dock/`, styled after Deepin 15. It has the launcher and workspaces on the left, `wlr/taskbar` in the middle, and tray, clock, trash count and power actions on the right.
- `floatfin sway` changes layout, gaps, borders, smart gaps and borders, focus-follows-mouse, bar position and the dock. Choices persist in `~/.config/sway/config.d/`. There is a menu on **Super + Shift + m** and a `doctor` command that checks bindings.
- `floatfin keyboard` changes the layout for every keyboard and remembers it. It supports a second layout with a toggle key, and `--system` for the console and greeter.
- A build-time check validates the Sway configuration, resolves every binding `exec` against the image, and parses the Waybar JSONC. A broken binding fails the build.
- SwayNotificationCenter, wlogout, swaylock, swayidle, cliphist, grim/slurp/grimshot, PolicyKit and GNOME Keyring are part of the session.
- The launcher is rofi, themed to match Waybar, with wofi as fallback. One wrapper serves **Super + d**, the bar button and clipboard history.
- The full keybinding list is at `/usr/share/floatfin/keybinds.txt` and opens with **Super + Shift + /**.

### Applications and integration

- GTK apps: Nemo, Pluma, Engrampa, Atril, Eye of MATE, Galculator, GParted, GNOME Disk Utility, Simple Scan, Seahorse, LXAppearance, Yad, Pavucontrol, Blueman, NetworkManager connection editor, Transmission GTK and Celluloid.
- Deepin dark GTK theme and Bloom icons as the default, applied at build time to the dconf defaults, both `settings.ini` files and `/etc/floatfin/theme`. Adwaita and Papirus are the fallback.
- Noto Sans and matching GTK 3 and GTK 4 settings. `lxappearance` handles per-user changes.
- Night light through gammastep. `floatfin night` saves the choice, writes gammastep's config for a position, keeps one instance running, and restores it on login.
- Qt 6 on Wayland with the Adwaita decoration plugin. Portals handle file dialogs, screenshots and screencasting.
- FUSE 2 and 3, `fuse-overlayfs`, `sshfs` and NTFS-3G.
- RPM Fusion codecs, with a build check that fails if a required package is missing.
- One shell environment for bash, zsh and fish: fish as the login shell, Starship for all three, zsh autosuggestions and syntax highlighting, bash history search and completion, fish functions and completions, and a Floatfin fastfetch card.
- SSH, Cockpit, Podman/Buildah/Skopeo, Distrobox, libvirt/virt-manager, Steam, GameMode, Gamescope and MangoHud.
- A service policy that enables what Floatfin needs and disables noisy or irrelevant Fedora units, with checks before each change.
- Homebrew through Universal Blue's brew module: baked into the image, copied on first boot, added to `PATH` for interactive shells only, updated daily, with a Brewfile at `/usr/share/floatfin/homebrew/floatfin-cli.Brewfile`.
- Universal Blue extras: `ublue-os-udev-rules`, `ublue-os-libvirt-workarounds` and `flatpak-appstream-refresh.service`. `uupd`, `ujust` and the Universal Blue branding helpers stay out.

### Branding

- `/usr/share/backgrounds/floatfin/pexels-costa-18483100.jpg` is the default wallpaper for Sway and swaylock. The collection has 47 files from Pexels and Wallhaven.
- The SDDM greeter uses Fedora's Sway theme with `pexels-udatommo-34346989.jpg`.
- `branding/floatfin-tux.png` is the logo source for the pixmap, Plymouth watermark, fastfetch card and website.
- `floatfin wallpaper` lists, sets, cycles, randomises and restores wallpapers, and reapplies the choice on login.
- The installer builds `Floatfin-Live` and `Floatfin-Latest-Live` ISOs.

## Next

### Test on real hardware

- Boot each live ISO in UEFI mode, install to disk, and confirm the installed system reaches Sway, Waybar and the dock.
- Test hybrid graphics, external displays, HiDPI scaling, touchpads, suspend/resume and Bluetooth audio.
- Confirm that `bootc switch`, `bootc upgrade` and `bootc rollback` preserve `/etc` and home, and that the previous deployment still boots.
- Check the installer with plain partitions, LVM, Btrfs and an existing Windows dual-boot.

### Desktop

- Add a first-login notification that points at the cheat sheet and the wallpaper folder. No wizard.
- Check the dock's taskbar and tray icons against Bloom and Papirus on each channel.
- Review the lock screen and power menu with the current wallpaper.
- Add per-output scale examples for 1080p, 1440p and 4K displays.

### Packaging

- Audit every feature for packages that exist on Fedora 43 and 44. `skip-unavailable` keeps older channels building, but dropped packages should be documented or replaced.
- Re-check RPM Fusion package names after each Fedora release, especially `libavcodec-freeworld`, `mesa-va-drivers-freeworld` and `steam`.
- Confirm that `libva-intel-media-driver` is the right choice for current Intel GPUs and document the AMD equivalent.
- Compare `xdg-desktop-portal-gnome` with `-gtk` and `-wlr` for screen sharing in Firefox and Chromium.

### Fedora 45 and later

- Move `stable` and `latest` to Fedora 45 after the base settles. The channel names stay the same.
- Re-check package renames, systemd unit names and Sway defaults before each move.
- Rebuild and boot every ISO after the move, then run `cosign verify` against the new image.

## Known gaps

- The wallpapers ship as supplied. Artwork credits belong with the images.
- The desktop has not been tested on physical hardware across every channel.
- The live ISO uses the titanoboa installer. Secure Boot enrollment of a custom key is not part of Floatfin, because the image uses Fedora's signed kernel and shim.
- `download-iso.sh` depends on the archived `build-container-installer` image. The supported path is the titanoboa workflow.
- Encrypted DVDs are not supported because `libdvdcss` is not distributed by RPM Fusion.
- Sway uses static wallpapers. The day/night XML files are included for compatibility but are not used by the session.
- The website download card depends on GitHub Actions artifacts, which expire after seven days.
- There is no automated test that boots an image. CI checks the build and syntax; runtime testing is manual.
