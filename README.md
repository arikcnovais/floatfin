# Floatfin

A personal Fedora Sway Atomic image with the desktop already set up.

Fedora's Sway session, Waybar, rofi and keybindings are still there. Floatfin
adds the things I want after a fresh install: a dock, an application drawer,
notifications, clipboard history, screenshots, a lock screen, GTK apps, codecs,
a Deepin theme and icon set, light and dark mode, and fish as the login shell.

The image is built with [BlueBuild](https://blue-build.org) on top of Fedora
Sway Atomic. Fedora packages are not patched. Configuration is layered into
`/etc`, so a Fedora update can improve the base without wiping the setup. An
update replaces the whole system image, and the previous deployment stays in
the boot menu.

This is a personal project, not an official Fedora spin.

**[Read the user guide](docs.md)** for the desktop, the `floatfin` command,
updates and troubleshooting.

## Channels

| Channel | Base | Image |
| :--- | :--- | :--- |
| `stable` | Fedora 44 | `ghcr.io/arikcnovais/floatfin:stable` |
| `latest` | Fedora 44 | `ghcr.io/arikcnovais/floatfin:latest` |

Both channels have the same desktop. `stable` is the release channel. `latest`
follows every successful build.

## Install

From an existing Fedora Atomic or bootc system:

```bash
sudo bootc switch ghcr.io/arikcnovais/floatfin:stable
systemctl reboot
```

Use `latest` instead of `stable` for the newest build. Home directories are
untouched. To go back, run `sudo bootc rollback` or pick the previous
deployment in the boot menu.

Verify a published image:

```bash
cosign verify --key cosign.pub ghcr.io/arikcnovais/floatfin:stable
```

The **Build Live ISOs** workflow produces `floatfin-stable-live-amd64.iso` and
`floatfin-latest-live-amd64.iso`. Check the artifact with
`sha256sum -c *.iso-CHECKSUM`, then write it to a USB stick. The full
instructions are in [docs.md](docs.md#live-iso).

## Build

```bash
./build-image.sh recipes/floatfin-stable.yml
```

The default recipe is `recipes/floatfin-stable.yml`. `build-image.sh` uses
Podman and the BlueBuild CLI. Set `BUILD_DRIVER=docker` to use Docker instead.
Both recipes include `recipes/features/floatfin.yml`.

## Notes

- Sway is extended with drop-ins, not patched packages. User overrides in
  `~/.config/sway/config.d/` still win.
- The Waybar on top uses Fedora's palette. The dock and GTK apps follow the
  selected GTK and icon theme.
- `libdvdcss` is not shipped, so encrypted DVDs are not supported.
- Sway uses static wallpapers. The day/night XML files are included for
  compatibility but are not used by the session.

## Credits

Floatfin depends on the Fedora Project, the Fedora Sway SIG, Sway and wlroots,
nwg-piotr's nwg-shell tools, Alexays' Waybar and the BlueBuild project. The live
ISO build follows the titanoboa and Universal Blue installer approach.

The logo is Tux, drawn by Larry Ewing for the Linux kernel, wearing a hat.
Wallpapers come from Pexels and Wallhaven.

Floatfin is an unofficial personal project and is not affiliated with the
Fedora Project.
