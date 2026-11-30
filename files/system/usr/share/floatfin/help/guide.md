# Floatfin guide

Floatfin is an immutable Fedora GNOME desktop built with BlueBuild on Universal
Blue's Silverblue main. This guide is the offline copy: the same text is in the
control centre, under Offline guide, and on disk at
`/usr/share/floatfin/help/guide.md`.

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
`/usr/libexec/floatfin/theme-setup --force`.

## Appearance

Floatfin Appearance (`floatfin-material`) is the GTK4 window for the look:

- Colour from the wallpaper, from a picked colour, or from a shipped palette.
- Light, dark or follow the system.
- Top bar layout.
- Night light and performance mode.

The same actions exist in the terminal:

- `floatfin theme apply` recolours everything from the current wallpaper.
- `floatfin theme color '#4f6f52'` recolours from one colour.
- `floatfin theme preset` lists and applies the shipped palettes.
- `floatfin theme layout` changes the top bar.
- `floatfin appearance mode light` switches the colour scheme.
- `floatfin performance on` disables animations on older hardware.

GNOME picks up GTK colours immediately; the shell needs the next login, because
GNOME Shell on Wayland cannot be restarted in place.

## Control Centre

Floatfin Control Centre is the ATT-style window for the system:

- Edition, kernel, architecture and the current deployment
  (`bootc status`, or `rpm-ostree status` on older systems).
- Check for updates, stage an update, restart, roll back.
- Firewall state, with a switch to enable firewalld.
- Flatpak updates and removal of unused runtimes.
- Autostart entries in `~/.config/autostart`.
- Per-user systemd services.
- The offline guide you are reading.

System actions ask for confirmation and then for your password through pkexec.
Nothing runs as root without that dialog.

## Login screen wallpaper

GDM reads its background from its own account and from the system database
`/etc/dconf/db/gdm`, and it cannot read your home directory. To use your
wallpaper there:

- `floatfin gdm apply` copies the picture into gdm's home, writes an override
  in `/etc/dconf/db/gdm.d/` and recompiles the database.
- `floatfin gdm status` shows what the login screen currently uses.
- `floatfin gdm reset` removes the copy and returns to the image default.

The Control Centre has the same actions under Login screen wallpaper. The image
ships a themed login screen with the Floatfin wallpaper, so it looks right even
if you never run the command. Applying your own picture needs your password
once, because GDM's files belong to another account.

## Applications

Everyday apps are simple GTK4 apps: Files, Console, Text Editor, Papers, Loupe,
Calculator, Clocks, Weather, Maps, Connections, Disks, System Monitor, Software,
Seahorse and Simple Scan.

Productivity and creative work: LibreOffice, Thunderbird, GIMP, Inkscape, OBS
Studio and Snapshot.

For an immutable system: GNOME Tweaks, Extensions, Flatseal, Extension Manager,
Warehouse, Refine, Mission Center and Cockpit (https://localhost:9090).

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

After an update, `floatfin theme update` refreshes your user copy of the theme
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
floatfin theme update
/usr/libexec/floatfin/theme-setup --force
```

If colours do not change, `floatfin doctor` checks the theme, matugen, the shell
and the extensions, and says what is missing.

Logs:

```
journalctl -b -p err
journalctl --user -u floatfin-theme-setup -b
```
