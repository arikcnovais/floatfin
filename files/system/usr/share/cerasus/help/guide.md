# Cerasus guide

Cerasus is an immutable Fedora GNOME desktop built with BlueBuild on Universal
Blue's Silverblue main. This guide is the offline copy: the same text is in the
control centre, under Offline guide, and on disk at
`/usr/share/cerasus/help/guide.md`.

## First login

Three things happen once per account so the look belongs to the user rather than
the read-only image:

- The Material theme is copied to `~/.themes/Material-Gnome` and the GTK4
  stylesheets are linked into `~/.config/gtk-4.0`.
- User Themes is pointed at the theme, and Dash to Dock, AppIndicator, Caffeine
  and Just Perfection are enabled.
- Flatpak apps get read-only access to the GTK config and theme directories.

The shell stylesheet loads at login. If the panel is not themed on the very
first boot, log out and back in once. Re-run the setup by hand with
`/usr/libexec/cerasus/theme-setup --force`.

The first login also opens **Cerasus Setup**. It is short, and it asks the
questions this guide would otherwise answer later: dark or light, which
palette, animations off on a slow machine, and which extensions to keep. It
also explains the two ideas behind an immutable desktop: the system is one image
that an update replaces, and apps come from Flatpak unless a Fedora package is
layered on top. Nothing it does needs a password.

One page lists the Flatpaks Cerasus ships (Bazaar, Refine, Extension Manager,
Flatseal, Warehouse, Mission Center) and their real state: installed, still
installing on this first login, or missing. If something is missing, one button
installs it and the progress bar shows the download; nothing is hidden behind a
spinner that never moves.

Open it again from the Control Centre (**Launch the tour again**) or with
`cherry tour`. `cherry-tour --reset` makes it appear at the next login too.

Every Cerasus app — Appearance, Control Centre, News, this tour, Calculator,
Clocks, Notes and Web apps — is translated into Portuguese (Brazil), Spanish,
Japanese, Russian and Ukrainian, and the app names in the grid follow too. `LANG=pt_BR.UTF-8 cherry-calculator` tries one without logging out.

## Appearance

Cerasus Appearance (`cherry-material`) is the GTK4 window for the look:

- Colour from the wallpaper, from a picked colour, or from a shipped palette.
- Light, dark or follow the system.
- Desktop layouts: GNOME, macOS, Windows or Android, which move the dock
  and the window buttons together.
- The boot splash: the braille cherry in a circle, and a spinner in the
  Cerasus colours.
- Top bar style.
- Night light and performance mode.
- A contrast check for the palette the wallpaper produced.

The window has a category sidebar (Colours, Wallpaper, Desktop, Layouts,
Tools), like the other Cerasus apps.

The same actions exist in the terminal:

- `cherry theme apply` recolours everything from the current wallpaper.
- `cherry theme color '#4f6f52'` recolours from one colour.
- `cherry theme preset` lists and applies the shipped palettes.
- `cherry theme layout` changes the top bar.
- `cherry theme shell Cerasus-Slate` switches the shell to the cold grey
  theme (add `-Light` for its light palette).
- `cherry appearance layout macos` changes the desktop layout.
- `cherry appearance mode light` switches the colour scheme.
- `cherry performance on` disables animations on older hardware.

GNOME picks up GTK colours immediately; the shell needs the next login, because
GNOME Shell on Wayland cannot be restarted in place. Every command that changes
the shell says so afterwards, the appearance app shows the same sentence in a
banner with a Log out button, and `cherry session status` answers whether
something is still waiting. The mark clears itself at your next login.

If secondary text is hard to read at low brightness, the generated palette may
be too soft:

- `cherry theme contrast` measures the muted labels against their surfaces.
- `cherry theme contrast --brief` lists only the pairs below 4.5:1.
- A shipped palette, light mode or the `fidelity` scheme usually fixes it.

## Control Centre

Cerasus Control Centre is the ATT-style window for the system:

- Edition, kernel, architecture and the current deployment
  (`bootc status`, or `rpm-ostree status` on older systems).
- Check for updates, stage an update, restart, roll back.
- Firewall state, with a switch to enable firewalld.
- Flatpak updates and removal of unused runtimes.
- Autostart entries in `~/.config/autostart`.
- Per-user systemd services.
- **Welcome**: launch the tour again, check or set up Android apps, and open the
  release notes.
- The offline guide you are reading.

System actions ask for confirmation and then for your password through pkexec.
Nothing runs as root without that dialog.

## Login screen wallpaper

GDM reads its background from its own account and from the system database
`/etc/dconf/db/gdm`, and it cannot read your home directory. To use your
wallpaper there:

- `cherry gdm apply` copies the picture into gdm's home, writes an override
  in `/etc/dconf/db/gdm.d/` and recompiles the database.
- `cherry gdm status` shows what the login screen currently uses.
- `cherry gdm reset` removes the copy and returns to the image default.

The Control Centre has the same actions under Login screen wallpaper. The image
ships a themed login screen with the Cerasus wallpaper, so it looks right even
if you never run the command. Applying your own picture needs your password
once, because GDM's files belong to another account.

## Applications

Everyday apps are simple GTK4 apps: Files, Ptyxis, Notes, Papers, Loupe,
Calculator, Clocks, Weather, Maps, Connections, Disks, Bazaar, Seahorse and
Simple Scan.

Notes, Calculator, Clocks and Web Apps are Cerasus's own:

- Notes keeps Markdown files in `~/Documents/Cerasus Notes` with a live
  preview, search and autosave.
- Calculator has a keypad and a scientific strip, keeps history between
  sessions and converts units.
- Clocks has world clocks, a timer and a stopwatch.
- Web Apps turns a website into an app-grid entry; the launcher uses GNOME
  Web or Chromium app mode when one is installed, and a Firefox window
  otherwise.

Bazaar is the store: a libadwaita Flathub browser that replaces GNOME Software,
which is no longer installed.

Productivity and creative work: LibreOffice, Thunderbird, GIMP, Inkscape, OBS
Studio and Snapshot.

For an immutable system: Refine, Extension Manager, Flatseal, Warehouse,
Mission Center and Cockpit (https://localhost:9090).

## Gaming and retrogaming

Installed as native packages: Steam, GameMode, Gamescope, MangoHud with the
32-bit build, Vulkan tools, and Universal Blue's controller rules.

Installed as Flatpaks: Heroic, Lutris, Bottles, ProtonUp-Qt, GOverlay and
RetroArch.

Launch options worth knowing:

- `mangohud %command%` shows the FPS overlay.
- `gamescope -W 1920 -H 1080 -f -- %command%` scales and limits frames.
- `gamemoderun %command%` raises priority; Steam does this automatically.

RetroArch's Online Updater downloads emulator cores. Heroic handles Epic and
GOG, and ProtonUp-Qt installs Proton-GE.

`cherry doctor` lists which of those tools and launchers are present.

## Android apps

Waydroid runs Android in a container. The parts that go wrong on an immutable
system — the binder device, the container service and firewalld — are handled by
one command:

- `cherry waydroid status` reports container, binder, firewall and images.
- `cherry waydroid setup` checks all three first, then configures them and
  downloads the Android images. It asks for your password once.
- `cherry waydroid start` starts the session; `cherry waydroid ui` opens it.

If Android has no network, firewalld was not running when the container
started: `sudo systemctl enable --now firewalld`, then `cherry waydroid setup`.

## Older hardware

- zram gives compressed swap in RAM: half of memory, at most 4 GB, zstd.
- earlyoom kills the largest memory offender and is told never to prefer the
  shell, the session, PipeWire or systemd.
- Performance mode turns off GNOME and dock animations.

The power profile switch in quick settings comes from tuned-ppd, which
implements the power-profiles-daemon interface.

## Updates and rollback

Updates are a new image:

```
sudo bootc update
systemctl reboot
```

The previous deployment stays in the boot menu. Roll back from there, or:

```
sudo bootc rollback
systemctl reboot
```

After an update, `cherry theme update` refreshes your user copy of the theme
if the image's copy changed.

## Firewall and privacy

firewalld is enabled in the image. There is no telemetry, no crash uploader and
no account. Flatpak permissions are visible and editable in Flatseal.

## Troubleshooting

If the panel does not look Material, check that User Themes is enabled:

```
gnome-extensions list --enabled
gsettings get org.gnome.shell.extensions.user-theme name
```

If a GTK4 app looks like Adwaita, the links or the Flatpak grants are missing:

```
ls -l ~/.config/gtk-4.0
cherry theme update
/usr/libexec/cerasus/theme-setup --force
```

If colours do not change, `cherry doctor` checks the theme, matugen, the shell,
the extensions, the contrast of the palette and Android support, and says what
is missing. `cherry theme contrast --brief` explains a palette that is merely
hard to read rather than broken.

Logs:

```
journalctl -b -p err
journalctl --user -u cerasus-theme-setup -b
```
