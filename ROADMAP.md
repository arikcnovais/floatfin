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

- `float` now includes the actions people need after installation: `status`, `verify`, `rebase`, and `rollback`.
- `float doctor` reports what differs from the stock image: disabled services, missing packages, signing keys, update timers, extension compatibility, and failed units.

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

- The latency tag has no published before-and-after measurements yet. The test tool ships, but the numbers must come from the same hardware running both images.
- The CachyOS kernel, `ananicy-cpp`, and the `scx` schedulers are not shipped. They need packaging, Secure Boot guidance, and measurements first.
- Nothing checks that an enabled system service actually exists before the build enables it. A small pre-flight check would catch that earlier.
- ISO downloads expire after 7 days, so the download page depends on a recent successful build.
