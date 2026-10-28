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
- [ ] Grouped quick settings tweaks: night light schedule and a shorter list of
  visible toggles for small screens.
- [ ] Add a compatibility check to CI that verifies every enabled extension
  UUID still supports the GNOME version of each build. A GNOME bump should fail
  early and clearly, not ship a shell with a broken extension.
- [ ] Review the set on every GNOME release and drop anything that upstream now
  does natively (for example, if GNOME gains a built-in clipboard history).

### Quality of life

- [x] Silverblue keeps Fedora's automatic update timers. Both were disabled with
  nothing replacing them, so that edition had no automatic updates at all.
- [x] Bazzite gets the same desktop defaults and admin sockets as the other
  editions.
- [x] Ctrl+Alt+T opens a terminal on every edition.
- [ ] Restore Homebrew on the Silverblue edition (`ublue-brew` plus
  `ublue-setup-services` from the pre-seeded ublue COPR). The orphaned
  `ublue-overrides.yml` used to carry it; this needs a validated build because
  those packages are not part of stock Silverblue.
- [ ] Extend `float` with the day-2 actions people actually need: rollback,
  rebase, signature verification and a status summary, all in the same wizard.
- [ ] Ship a small `float doctor` that reports what is degraded compared to the
  stock image (disabled units, missing packages, key rotation state).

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
- [ ] A `latency-performance` tuned profile. `tuned` is currently disabled for
  RAM reasons, so this belongs to the latency tag only.
- [ ] Kernel arguments worth testing: `preempt=full`, `split_lock_detect=off`,
  `nowatchdog`, and `amd_pstate=active` on AMD laptops.
- [ ] `ananicy-cpp` for automatic nice levels, measured against the current
  default before being adopted.
- [ ] zram with lz4 for low-RAM machines, measured for responsiveness.
- [ ] Measurement harness: MangoHud frametimes, `cyclictest` for scheduling
  latency, and boot time on the same hardware before and after.

## Batch 3: gaming utilities and Fedora 45

### GUI helpers and gaming utilities

Prefer Flatpaks for GUI tools so the image does not grow, and only bake what
has to run early in the boot.

- [ ] LACT for GPU clocks, fans and power limits.
- [ ] GOverlay for building MangoHud configurations without hand-editing.
- [ ] ProtonUp-Qt for Proton and Wine GE builds.
- [ ] Protontricks for per-game Windows dependency fixes.
- [ ] Evaluate Faugus Launcher, Heroic and Bottles as Flatpaks rather than image
  packages.
- [ ] Keep `gamemode`, `gamescope` and 32-bit `mangohud` in sync with the
  Fedora release, and give `float` a gaming panel that explains
  `gamemoderun %command%` and `MANGOHUD=1 %command%`.

### Fedora 45 rebase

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

- The Silverblue edition has no Homebrew yet; see Batch 1.
- Nothing checks that an enabled systemd unit actually exists before the
  build enables it. A small pre-flight check would have caught the cockpit
  failure before the image build ran.
- ISO artifacts expire after 7 days, so the download page depends on a recent
  successful run.
