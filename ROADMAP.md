# Roadmap

This page explains what is finished, what is being worked on, and what is still open. It is a plan, not a promise: the order can change when a base image, a package, or a test result forces a different choice.

## How changes are approved

- **Keep the image light.** A new package must replace something, be needed by a feature in the README, or already be installed but unused.
- **Only ship working builds.** Every edition must build. A service is enabled only after the package that owns it is installed.
- **Measure before claiming an improvement.** Speed and memory changes need numbers from real hardware, not guesses.

## What is done

### Sky Shell

- Weather or Not is enabled. It was already installed, so this adds no extra download.
- The calendar shows week numbers.
- Night light runs from 21:00 to 07:00.
- Just Perfection hides the airplane-mode and backlight tiles so the quick-settings grid fits small screens. Both tiles can be restored from Just Perfection's preferences.
- Every build checks that the enabled GNOME extensions support the GNOME version in that image. If one does not, the build fails with the extension name and the versions it supports. The same check runs on a live system through `float doctor`.
- `float sky` turns the desktop into a small terminal control panel: curated presets, any shipped wallpaper, accent color, light/dark, a random look, a focus mode, and a reset to the default. It only writes user settings, so it works on every edition and survives image updates.

### System and updates

- Silverblue keeps Fedora's automatic update timers. On Universal Blue images, `uupd` handles updates instead.
- Bazzite gets the same desktop defaults and admin sockets as the other editions.
- `Ctrl+Alt+T` opens a terminal on every edition.
- Homebrew (a package manager for command-line tools) is available on the Silverblue edition through the pre-seeded `ublue-os/packages` COPR (a Fedora package repository).

### Everyday tools

- `float` now includes the actions people need after installation: `status`, `update`, `verify`, `rebase`, and `rollback`.
- `float doctor` reports what differs from the stock image: disabled services, missing packages, signing keys, update timers, extension compatibility, shell files, Qt/Wayland, portals, FUSE, Budgie packages, and failed units.
- bash, zsh and fish share one integration layer: the same environment, guarded aliases, Starship prompt, zoxide, atuin, fzf and `float` completions. zsh and fish are installed on every edition and registered in `/etc/shells`; `float shell set` switches the login shell.
- `float shell aliases on|off` turns the eza/bat/rg/... short names off per user without removing the tools.

### Desktop integration

- Qt 6 apps run natively on Wayland, with Adwaita-style window decorations from `qt6-qtwayland-adwaita-decoration`; Qt reads the GTK font and icon theme from GSettings instead of a global platform-theme override.
- `xdg-desktop-portal-gtk` provides the file picker on Budgie; the GNOME editions keep the GNOME portal.
- FUSE 2 and 3, fuse-overlayfs, sshfs, NTFS-3G and AppImage runtimes are installed on every edition. `float fuse mount` wraps sshfs with reconnect and keepalive options.
- `float integration` reports GTK, Qt, portals and FUSE; `float fuse` and `float budgie` cover the rest.
- `float-terminal` is the default terminal launcher on every edition (Ptyxis on GNOME, Konsole on Budgie), so Ctrl+Alt+T cannot point at a missing binary.

### Budgie

- Budgie 10.10 on labwc is the base. The edition adds Qt Wayland (Konsole, Dolphin, Kate, Ark and Discover are Qt apps), `gtklock` (Fedora retired budgie-screensaver), `budgie-desktop-view`, a PDF viewer, Disks, and GVfs MTP/AFC/SMB backends for phones and network shares.
- Budgie's dark panel and the terminal default are set in the gschema override; `float budgie dark|light` and `float budgie icons` only write user settings.
- Fedora's automatic update timer stays enabled on Budgie and Silverblue because neither base ships `uupd`.

### Codecs

- The Silverblue, Budgie and MacBook editions enable RPM Fusion free and nonfree and install `libavcodec-freeworld`, `gstreamer1-plugins-bad-freeworld`, `gstreamer1-plugins-ugly`, `gstreamer1-plugin-openh264`, `ffmpeg`, `mesa-va-drivers-freeworld` and `libva-intel-media-driver`.
- Installing the freeworld packages replaces Fedora's `ffmpeg-free`/`libavcodec-free` stubs in the same transaction; the build fails if the codec packages are missing afterwards.
- `libdvdcss` is not distributed by RPM Fusion and is not shipped; DVDs must be unencrypted for playback.

### MacBook edition

- `floatfin:macbook` is built on the Budgie edition. It builds Broadcom's `wl` module from RPM Fusion's `akmod-wl` during the image build, for the exact kernel in the image, and removes the compiler/kernel-devel/akmod toolchain afterwards.
- `mem_sleep_default=deep` gives these machines working S3 suspend; `thermald` is enabled and `lm_sensors`/`powertop` are installed.
- Covers the BCM4331/BCM4360/BCM4352 cards that need `wl`; the newer BCM43602/BCM4350 are handled by the in-kernel `brcmfmac` driver. The module is unsigned, so Secure Boot must be off or the module signed and enrolled in MOK.

### Gaming

- GOverlay is installed as a Flatpak (a packaging format for desktop apps) on first boot for building MangoHud configurations.
- ProtonUp-Qt is installed as a Flatpak on first boot for Proton and Wine GE builds.
- `gamemode`, `gamescope`, and 32-bit `mangohud` stay in sync with the Fedora release, and `float gaming` explains the Steam launch options.
- Lutris and Bottles were reviewed. Both are available as Flatpaks but are not preinstalled, because they are large, change often, and duplicate Steam's Proton management.

### Optional latency image

- `floatfin:latency` includes a `latency-performance` tuned profile.
- It also uses these kernel arguments for testing: `preempt=full`, `split_lock_detect=off`, `nowatchdog`, and `amd_pstate=active`.
- zram with lz4 (compressed RAM that acts like extra memory) is configured for low-memory machines.
- `float latency` records scheduling latency with cyclictest, boot time with `systemd-analyze`, and the MangoHud setup for games. Results are saved to `~/float-latency-<timestamp>.log`.

## What is next

### Sky Shell

- Review the extension set on every GNOME release and remove anything GNOME now does natively. For example, if GNOME gains built-in clipboard history, Clipboard History can go.
- Sky Shell, wallpaper, font, and branding updates should arrive with the next scheduled build. Users should not need to do anything.

### Lower latency

- Evaluate the CachyOS kernel (an alternative kernel tuned for speed) from the `bieszczaders/kernel-cachyos` COPR. It must install with `kernel-install` and survive updates and rollbacks.
- Ship the CachyOS kernel only in the separate `floatfin:latency` tag first, so a bad boot cannot affect the main images.
- Document Secure Boot. COPR kernels are not signed by Fedora, so users would need to enrol a MOK key (a key they trust in Secure Boot) or turn Secure Boot off.
- Audit kernel modules and 32-bit graphics libraries before promoting a new kernel.
- Try `scx_lavd` for gaming and `scx_bpfland` for desktop use from `scx-scheds`. These are schedulers: they decide which program runs next. Apply them per session, not to the default image.
- Evaluate `ananicy-cpp`, which adjusts program priority automatically. It is not packaged in Fedora 44, and no third-party scheduler repository has been added.

### Gaming tools

- Evaluate LACT for GPU clocks, fans, and power limits.
- Evaluate Protontricks for per-game Windows dependency fixes.
- Evaluate Faugus Launcher and Heroic as Flatpaks.

### Fedora 45

This work is blocked for now. As of 28 October 2026, the Bluefin, Bazzite, and Silverblue bases still build on Fedora 44, so there is nothing to move to yet.

- Move `floatfin-latest` to the Fedora 45 Bluefin builds, `floatite` to the matching Bazzite release, and Silverblue to 45. GTS stays one release behind.
- Re-check every enabled extension against GNOME 51 on extensions.gnome.org before the move.
- Re-check package names that have changed before, including `cockpit-ws`, `mangohud.i686`, the `negativo17` gaming packages, and the `ublue-*` COPR packages.
- Rebuild the live ISO, boot it, and test Secure Boot, the installer, the Plymouth watermark, and the wallpaper picker.
- Re-run the signing flow and confirm `cosign verify --key cosign.pub` against a freshly built image.

## Known gaps

- The MacBook edition's `wl` module is unsigned. Secure Boot must be turned off (or the module signed and enrolled with MOK) before Wi-Fi works.
- The MacBook FaceTime HD camera needs the out-of-tree `facetimehd` driver and is not supported. T2 Macs (2018 and newer) are out of scope.
- The Universal Blue Onyx and silverblue-main images still track Fedora 41, so the Budgie and Silverblue editions stay on the Fedora Atomic quay.io bases for Fedora 44. Revisit when Universal Blue publishes a 44-based Budgie image.
- RPM Fusion codecs on the Silverblue and Budgie editions switch the non-free repo away from negativo17. The VLC and gaming packages installed earlier in the build stay in the image, but the two repo families are not mixed afterwards.
- The latency tag has no published before-and-after measurements yet. The test tool ships, but the numbers must come from the same hardware running both images.
- The CachyOS kernel, `ananicy-cpp`, and the `scx` schedulers are not shipped. They need packaging, Secure Boot guidance, and measurements first.
- Nothing checks that an enabled system service actually exists before the build enables it. A small pre-flight check would catch that earlier.
- ISO downloads expire after 7 days, so the download page depends on a recent successful build.
