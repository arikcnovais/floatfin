# Roadmap

Work is grouped into batches so each one can be validated on every image tag
before it ships. The rules are simple:

- **No net bloat.** A package has to replace something, be needed by a feature
  the README promises, or already be installed but unwired. Extensions and
  dconf keys are free, so they come first.
- **Green builds.** A batch lands only when `floatfin-*` and `floatite` build.
  Services get enabled only after the package that owns them is installed
  (`cockpit.socket` broke a build once for exactly that reason).
- **Measured, not claimed.** Latency and memory work reports numbers from real
  hardware before anything is called an improvement.

## Batch 1: quality of life and Otter Shell

Rolling work. Every item here is small, reversible and adds no payload weight.

### Otter Shell

- [x] Enable **Weather or Not**. It was already installed and never enabled, so
  it was dead weight in the image.
- [x] Week numbers in the calendar popover.
- [x] Grouped quick settings tweaks: night light runs 21:00–07:00, and Just
  Perfection hides the airplane-mode and backlight tiles so the grid fits small
  screens. Both tiles remain in Settings and can be restored from Just
  Perfection's preferences.
- [x] Add a compatibility check to CI that verifies every enabled extension
  UUID still supports the GNOME version of each build. `float-check-extensions`
  runs at the end of every image build (all tags), reads each installed
  extension's `metadata.json`, and fails with the UUID and supported versions
  when the build's GNOME Shell is out of range. It is also installed in the
  image and called by `float doctor`.
- [ ] Review the set on every GNOME release and drop anything that upstream now
  does natively (for example, if GNOME gains a built-in clipboard history).

### Quality of life

- [x] Silverblue keeps Fedora's automatic update timers. `optimize-gnome.sh`
  now only disables `rpm-ostreed-automatic.timer` and
  `flatpak-system-update.timer` when `uupd.timer` exists, and the Silverblue
  overrides enable `rpm-ostreed-automatic.timer` explicitly. Fedora 44 no
  longer ships `flatpak-system-update.timer` at all, so the overrides enable it
  only when the base provides it; otherwise GNOME Software's automatic updates
  cover Flatpaks.
- [x] Bazzite gets the same desktop defaults and admin sockets as the other
  editions.
- [x] Ctrl+Alt+T opens a terminal on every edition.
- [x] Restore Homebrew on the Silverblue edition (`ublue-brew` plus
  `ublue-setup-services` from the pre-seeded `ublue-os/packages` COPR).
  `features/homebrew.yml` installs both, enables `brew-setup.service` and the
  brew timers, and enables the ublue setup services. Package availability and
  the shipped units were verified against the Fedora 43/44 COPR; the Silverblue
  image build remains the gate.
- [x] Extend `float` with the day-2 actions people actually need: `status`,
  `verify`, `rebase` and `rollback` (also under the menu's Day-2 & recovery
  entry), all in the same wizard.
- [x] Ship a small `float doctor` that reports what is degraded compared to the
  stock image: disabled/masked units, missing packages, signing-key rotation
  state, automatic-update timer state, extension compatibility and failed units.

### Rolling features

- Otter Shell, wallpapers, fonts and branding updates land in the next scheduled
  build with no user action.
- Upstream base changes are picked up automatically. When Bluefin or Bazzite
  changes a unit, package or extension, the batch is re-validated before the
  next tag moves.

## Batch 2: low latency and the CachyOS kernel

Goal: lower input and frame latency for gaming and audio work without making
the atomic base fragile.

### Kernel

The latency tag currently uses the stock Fedora kernel. The CachyOS kernel is
not shipped yet; the items below are the gate before it can become a tag.

- [ ] Evaluate the CachyOS kernel from the `bieszczaders/kernel-cachyos` COPR
  (x86_64-v3 builds). It has to install through `kernel-install` and survive
  bootc upgrades and rollbacks.
- [ ] Ship it as a separate tag first (`floatfin:latency`) instead of replacing
  the default kernel, so a bad boot cannot take the main images with it.
- [ ] Document Secure Boot: COPR kernels are not signed by Fedora, so users have
  to enrol a MOK or turn Secure Boot off. This is the main reason it stays
  opt-in.
- [ ] Audit out-of-tree modules (akmods) and 32-bit graphics libraries against
  the new kernel before promoting it.

### Low latency tuning

These work on the stock kernel and can be evaluated independently:

- [ ] `scx_lavd` for gaming and `scx_bpfland` for desktop use, from
  `scx-scheds`. Applied per session, not baked into the default image.
- [x] A `latency-performance` tuned profile, shipped only in
  `floatfin:latency` (`tuned.service` stays disabled on the default images).
  Measurements are still pending.
- [x] Kernel arguments shipped to `floatfin:latency` for testing:
  `preempt=full`, `split_lock_detect=off`, `nowatchdog`, `amd_pstate=active`.
  Measurements are still pending.
- [ ] `ananicy-cpp` for automatic nice levels, measured against the current
  default before being adopted. It is not packaged in Fedora 44; no third-party
  scheduler COPR has been added.
- [ ] zram with lz4 for low-RAM machines, measured for responsiveness. The
  `min(ram / 2, 4096)` lz4 configuration ships in `floatfin:latency`; the
  measurement is still pending.
- [x] Measurement harness: `float latency` records cyclictest scheduling
  latency, `systemd-analyze` boot time and the MangoHud frametime setup, and
  appends the report to `~/float-latency-<timestamp>.log`.

## Batch 3: gaming utilities and Fedora 45

### GUI helpers and gaming utilities

Prefer Flatpaks for GUI tools so the image does not grow, and only bake what
has to run early in the boot.

- [ ] LACT for GPU clocks, fans and power limits.
- [x] GOverlay for building MangoHud configurations without hand-editing.
  Installed as the `io.github.benjamimgois.goverlay` Flatpak on first boot.
- [x] ProtonUp-Qt for Proton and Wine GE builds. Installed as the
  `net.davidotek.pupgui2` Flatpak on first boot.
- [ ] Protontricks for per-game Windows dependency fixes.
- [ ] Evaluate Faugus Launcher and Heroic as Flatpaks. Lutris and Bottles were
  evaluated: both are available as Flatpaks (`net.lutris.Lutris`,
  `com.usebottles.bottles`) but are not preinstalled, because they are large,
  update often and duplicate Steam's Proton management.
- [x] Keep `gamemode`, `gamescope` and 32-bit `mangohud` in sync with the
  Fedora release (unpinned packages, rebuilt with every base), and `float
  gaming` explains `gamemoderun %command%` and `MANGOHUD=1 %command%`.

### Fedora 45 rebase

Blocked: as of 2026-10-28 the Bluefin, Bazzite and Silverblue bases all still
build on Fedora 44, so there is nothing to rebase to yet. Keep the extension
check green before moving this batch.

- [ ] Move `floatfin-latest` to the Fedora 45 Bluefin builds, `floatite` to the
  matching Bazzite release, and Silverblue to 45. GTS stays one release behind.
- [ ] Re-verify every enabled extension against GNOME 51 on
  extensions.gnome.org before the bump.
- [ ] Re-check package names that have moved before: `cockpit-ws`,
  `mangohud.i686`, `negativo17` gaming packages, `ublue-*` from the COPR.
- [ ] Rebuild the live ISO, boot it, and test Secure Boot, the installer, the
  Plymouth watermark and the wallpaper picker.
- [ ] Re-run the signing flow and confirm `cosign verify --key cosign.pub`
  against a freshly built image.

## Known gaps

- The latency tag has no published before/after measurements yet. The harness
  ships, but the numbers have to come from the same hardware running both tags.
- The CachyOS kernel, `ananicy-cpp` and the `scx` schedulers are not shipped:
  they need packaging, Secure Boot guidance and measurements first.
- Nothing checks that an enabled systemd unit actually exists before the
  build enables it. A small pre-flight check would have caught the cockpit
  failure before the image build ran (the extension check covers extensions,
  not units).
- ISO artifacts expire after 7 days, so the download page depends on a recent
  successful run.
