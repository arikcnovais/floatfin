# Roadmap

Cerasus is a small layer on Universal Blue's Silverblue main: a GNOME desktop
that is themed, equipped and usable on first boot. The plan is to keep the base
current, keep the desktop working, and avoid a second desktop stack.

This is a plan, not a promise. Fedora, Universal Blue and GNOME release
schedules, package availability and hardware testing can change the order.

## Rules

- Silverblue main is the base. Fedora and Universal Blue packages are not
  patched. RPM Fusion provides codecs and Steam; the Arc themes and the Surpa
  icons are fetched at build time and pinned by commit and version.
- Two channels, one desktop. `stable` and `latest` share every feature module;
  a feature that works on one should work on both.
- No custom system meta-command. System work belongs to `bootc`, `rpm-ostree`,
  `systemctl` and `gsettings`. `cherry` is the exception and stays small: it
  changes user settings, colours and performance.
- Simple apps win. Prefer one GTK4/libadwaita app over two overlapping ones, and
  a Flatpak over a pinned image package when the software updates often.
- Configure, do not fork. GNOME, GDM and the extensions are stock packages,
  extended through dconf, `/etc` and the theme.
- Measure before claiming performance is better.

## Done

### Channels and builds

- Recipes build on `ghcr.io/ublue-os/silverblue-main`; `stable` follows Fedora
  44 and `latest` the newest Universal Blue tag.
- Image signing, cosign verification, the daily workflow, recipe validation and
  the two-ISO matrix are set up.
- `set-os-release.sh` stamps the channel from the Fedora version.

### Desktop

- GNOME on Wayland with GDM. Universal Blue's codecs, RPM Fusion, controller
  rules and automatic updates come from the base.
- User Themes, Dash to Dock, AppIndicator, Caffeine, GSConnect and Just
  Perfection are installed as Fedora packages and enabled on first login. The
  background-logo extension is left disabled so the wallpaper stands alone.
- dconf defaults set the Arc theme, Surpa icons, dark mode, fonts,
  touchpad behaviour, the dock and the favourites. Nothing is locked.
- `cerasus-theme-setup.service` links the GTK4 stylesheets, writes the GTK,
  icon and shell theme names, enables the shell theme and extensions, and grants
  Flatpak apps read-only theme access once per user.

### Arc and Surpa

- The eight Arc colours (light and dark each) come from the kiro-arc packages,
  extracted into `/usr/share/themes` at build time.
- The packages ship no shell stylesheet, so `install-arc-themes.sh` generates one
  per colour from Arc's own `gnome-shell.css`, with the accent remapped.
- Surpa is unpacked from the vendored tarball into `/usr/share/icons/Surpa`.
- `cherry theme` and the Cerasus Appearance GTK4 app switch the colour, the mode
  and the shell theme; Slate stays available as a cold grey alternative.
- Inter and JetBrains Mono are the desktop and terminal fonts.

### Branding

- The Cerasus cherry is the mark, rendered from the braille art. It is the
  pixmap set (including the Fedora
  logo names GDM and apps look for), the Plymouth watermark, the website logo
  and favicon, and the fastfetch card.
- `ansi-logo.py` renders the terminal art with half blocks and truecolour, so
  the build no longer depends on chafa; chafa is still used when present.
- The desktop, lock screen and greeter start on `minimal-lake-vector-art.jpg`.
  `cherry wallpaper` changes it, and `cherry gdm apply` carries the choice to
  the greeter when asked.

### Applications

- Everyday apps are GTK4: Files, Ptyxis, Text Editor, Papers, Loupe, Clocks,
  Weather, Maps, Connections, Disks.
- Productivity and creative work: LibreOffice, Thunderbird, GIMP, Inkscape, OBS
  Studio, Snapshot.
- Immutable-system tools: Refine, Extension Manager, Flatseal, Warehouse,
  Mission Center, Cockpit.
- fish is the login shell, with Starship, fastfetch and the modern CLI set.

### Gaming and low-end hardware

- Steam, GameMode, Gamescope, MangoHud, Vulkan tools and Universal Blue's
  controller rules.
- Heroic, Lutris, Bottles, ProtonUp-Qt, GOverlay and RetroArch as Flatpaks.
- zram swap, earlyoom with session protection, power profiles and thermald.
- `cherry performance on` disables GNOME and dock animations on old hardware.

### System tools

- Cerasus Control Centre is a GTK4 window for deployment state, updates,
  rollback, the firewall, Flatpak maintenance, autostart entries, user services
  and the offline guide. System actions confirm, then use polkit; no command is
  built from typed text.
- Cerasus News reads bundled release notes and notifies once per image version.
- firewalld is enabled in the image, and there is no telemetry.

### Verification

- `check-gnome-config.sh` fails the build when the GTK3 and GTK4 stylesheets,
  the eight Arc shell stylesheets, the Surpa icons, the dconf defaults, the GTK4
  app or the `cherry` command is missing or invalid.
- Shell files are parsed and shellchecked in CI, including the new command and
  the three completions.

## Next

- Test the image on Intel HD 4000-era laptops and 4 GB machines, and record
  measured boot times and memory use before and after performance mode.
- Ship a curated set of GNOME extensions as a build-time download for the ones
  Fedora does not package (Blur my Shell, Vitals), with the same
  warn-and-continue policy as the icon theme.
- Add a Bazzite-style gamescope session for couch gaming, if it can be done
  without forking Universal Blue's session files.
- Grow the Control Centre with a kernel and driver page once bootc exposes a
  stable way to pin kernels on an immutable base.
- Add an NVIDIA channel based on silverblue-nvidia, with the same feature set.
- Offer a `ujust` recipe for the most common layered packages, so users do not
  need to remember the `rpm-ostree` incantation.
- Keep the theme pinned and bump it deliberately, reviewing upstream changes to
  the GTK4 and Shell templates first.
