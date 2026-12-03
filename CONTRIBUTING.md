# Contributing to Floatblue

Floatblue is one image, one desktop and a small set of commands. Changes are
welcome from anyone who has run it and found something to fix.

## Before you start

- `docs.md` is what the image is meant to be. A change that makes the desktop
  more complicated needs a reason, and it is worth saying what it is.
- Issues and pull requests live at
  <https://github.com/floatingskies/floatblue>.
- Taking part means agreeing to [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Build and test

Requires Podman and the BlueBuild CLI (`cargo install bluebuild`).

```bash
./build-image.sh --unsigned recipes/floatblue-stable.yml
```

`--unsigned` builds with `--no-sign`, which is what you want locally: the image
boots and runs, and the script refuses to push it. **Never publish an unsigned
image.** Published images are signed in CI, and the verification on a user's
machine stays exactly as it was.

`BUILD_DRIVER=docker` switches the driver and `BB_SKIP_VALIDATION=1` skips
recipe schema validation. The workflow in `.github/workflows/validate-recipes.yml`
runs the same checks CI will.

The build fails rather than ship a broken desktop:
`files/scripts/check-gnome-config.sh` checks the GTK3 and GTK4 stylesheets, the
the Flat Remix shell and icon sets, the dconf defaults and `floatblue`
itself.

A faster loop for a script change:

```bash
bash -n files/system/usr/bin/floatblue
python3 -m py_compile files/system/usr/bin/floatblue-material
bash files/system/usr/bin/floatblue doctor
bash files/system/usr/bin/floatblue box      # no root, no downloads
bash files/system/usr/bin/floatblue tune
```

## Where a change goes

| You want to | Put it in |
| --- | --- |
| add or drop a package | the matching `recipes/features/*.yml` |
| add a command or helper | `files/system/usr/bin/`, plus `floatblue help` and the completions |
| change an app entry | `files/system/usr/share/applications/` |
| change the look | `files/system/usr/share/themes`, `files/scripts/install-flat-remix-themes.sh` |
| change a default | `files/system/etc/`, and `files/scripts/check-*.sh` if it should be enforced |
| add documentation | `docs.md`, `README.md`, `help/guide.md`, `website/` |

One feature per module, so it can be removed again. A new shell script keeps
`set -euo pipefail`, comments why rather than what, and can be run twice.

## Conventions

- British spelling in prose: colour, behaviour, licence, organise.
- Bash is `/usr/bin/bash` with `set -euo pipefail`; no `sudo` inside a script
  unless the user invoked it as root deliberately.
- Never widen Flatpak access or disable a signature check to make something
  work. Fix the cause, or say why it cannot be fixed.
- Commit messages are one imperative sentence, then a short paragraph on why the
  change exists. No `Co-Authored-By` lines and no "Generated with" trailers.
- Every user-visible command gets a line in `floatblue help`, a completion entry and
  a paragraph in `docs.md`.

## Pull requests

- Say what you tested, on what hardware, and paste failing output if there is
  any.
- For a UI change, attach a screenshot, or say plainly that you could not see it
  rendered.
- Keep the diff to the change. Unrelated formatting belongs in its own pull
  request.

Thanks for testing on hardware the maintainer does not have. That is most of
what makes this a distribution rather than a personal desktop.
