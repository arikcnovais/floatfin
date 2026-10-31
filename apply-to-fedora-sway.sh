#!/usr/bin/bash
# Apply the Floatfin layer to a classic (dnf, non-atomic) Fedora Sway install.
#
# The BlueBuild image builds Floatfin from Fedora Sway Atomic. This script gives
# a plain Fedora Sway desktop the same packages, the same Sway/Waybar/dock
# configuration, the same GTK theme and icons, the same wallpapers and the same
# `floatfin` command — without rebuilding the OS image.
#
# Deliberately NOT applied, as requested:
#   * branding/                 (the fox logo sources)
#   * usr/share/pixmaps/        (Fedora/Floatfin logo pixmaps)
#   * usr/share/plymouth/       (boot splash watermark)
#   * set-os-release.sh         (rewrites the OS identity)
#   * render-fastfetch-logo.sh  (renders the brand PNG into ANSI art)
#
# The Homebrew module and the first-boot Flatpaks (GOverlay, ProtonUp-Qt) are
# BlueBuild/boot-specific, so they are not part of this script either.
#
# Usage:
#   sudo ./apply-to-fedora-sway.sh [all|packages|files|post]
#
# Every stage is idempotent: re-running it only installs what is missing and
# rewrites the same configuration files. Files that would be overwritten are
# backed up first, under /var/backups/floatfin-<timestamp>/.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_ROOT="$REPO_DIR/files/system"
STAGE="${1:-all}"
LOG_FILE="/var/log/floatfin-apply.log"
BACKUP_DIR="/var/backups/floatfin-$(date +%Y%m%d-%H%M%S)"

case "${1:-}" in
    -h | --help)
        cat <<'EOF'
Usage: sudo ./apply-to-fedora-sway.sh [stage]

Installs Floatfin's RPM package groups and configures this Fedora Sway
installation as the desktop the image ships.

Stages:
  all        packages, configuration files and post-install (default)
  packages   install the Floatfin RPM package groups (recipes/features/*.yml)
  files      install the configuration payload from files/system
  post       wire services and shells, compile dconf, validate Sway

Notes:
  * RPM Fusion free and nonfree are enabled automatically when missing;
    the codec and Steam packages come from there.
  * Branding, usr/share/pixmaps and the plymouth watermark are not applied,
    and the system keeps its own os-release.
  * Every stage is idempotent; replaced files are backed up under
    /var/backups/floatfin-<timestamp>/ and the run is logged to
    /var/log/floatfin-apply.log.
EOF
        exit 0
        ;;
esac

# Packages that failed to install, so the summary can name them instead of
# hiding a group behind a long dnf log.
FAILED_GROUPS=()

log() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

require_root() {
    [[ ${EUID:-$(id -u)} -eq 0 ]] || die "run this script as root (sudo $0 $STAGE)"
}

# ─── 1. Packages ─────────────────────────────────────────────────────────────
#
# Same grouping as recipes/features/*.yml. Each group is a separate dnf
# transaction: if one package in a group has an unsolvable dependency (Steam
# wants 32-bit libraries, for instance), only that group is reported and the
# rest of the desktop still lands.

install_group() {
    local name="$1"
    shift

    log ""
    log "==> $name"
    if dnf install -y --skip-unavailable --setopt=keepcache=True "$@"; then
        log "    $name: ok"
    else
        warn "$name: some packages could not be installed"
        FAILED_GROUPS+=("$name")
    fi
}

# The codec and gaming groups come from RPM Fusion. A stock Fedora Sway does
# not have it, so the transformation enables it instead of failing every group
# that needs a package from there.
ensure_rpmfusion() {
    if dnf repolist --enabled 2>/dev/null | grep -q '^rpmfusion-nonfree'; then
        log "RPM Fusion free and nonfree are already enabled"
        return 0
    fi

    local release
    release="$(rpm -E %fedora)"

    log "Enabling RPM Fusion free and nonfree for Fedora $release"
    if ! dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${release}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${release}.noarch.rpm"; then
        warn "could not enable RPM Fusion; codecs and Steam will be skipped"
        FAILED_GROUPS+=("rpmfusion")
    fi
}

# Starship is not in Fedora's repositories, and the shell layer is built around
# it, so the COPR upstream recommends for Fedora is enabled here. A failure is
# not fatal: without Starship, bash, zsh and fish fall back to plain prompts.
ensure_starship_repo() {
    if rpm -q --quiet starship 2>/dev/null || dnf list --available starship 2>/dev/null | grep -q '^starship'; then
        log "Starship is already installed or available from an enabled repository"
        return 0
    fi

    log "Enabling the atim/starship COPR for the Starship prompt"
    if ! dnf -y copr enable atim/starship >/dev/null 2>&1; then
        warn "could not enable atim/starship; the shells will use their built-in prompt"
        FAILED_GROUPS+=("starship-copr")
    fi
}

install_packages() {
    log "Installing Floatfin's Fedora packages"
    ensure_rpmfusion
    ensure_starship_repo

    install_group "sway-desktop" \
        sway sway-config-fedora sway-systemd xorg-x11-server-Xwayland \
        waybar foot rofi wofi nwg-drawer SwayNotificationCenter \
        wlogout swaylock swayidle swaybg brightnessctl playerctl gammastep \
        grim slurp grimshot wl-clipboard cliphist \
        lxqt-policykit gnome-keyring gnome-keyring-pam libsecret \
        pipewire wireplumber pipewire-pulseaudio pavucontrol \
        network-manager-applet blueman \
        google-noto-sans-fonts google-noto-sans-mono-fonts cascadia-code-nf-fonts

    # power-profiles-daemon is deliberately absent: Fedora Sway ships tuned-ppd,
    # which owns ppd-service and conflicts with it. Waybar's
    # power-profiles-daemon module works with either implementation.

    install_group "desktop-apps" \
        firefox nemo nemo-extensions pluma engrampa eom atril seahorse \
        galculator gparted gnome-disk-utility simple-scan yad lxappearance \
        celluloid mpv transmission-gtk \
        nm-connection-editor blueman \
        gvfs gvfs-fuse gvfs-mtp gvfs-smb gvfs-afc gvfs-gphoto2 \
        desktop-file-utils shared-mime-info xdg-utils xdg-user-dirs xdg-user-dirs-gtk

    install_group "fonts" \
        google-noto-serif-fonts google-noto-emoji-fonts liberation-fonts-all \
        dejavu-sans-fonts google-roboto-fonts google-roboto-mono-fonts \
        google-roboto-condensed-fonts google-crosextra-caladea-fonts \
        google-carlito-fonts adwaita-fonts-all cascadia-code-nf-fonts \
        jetbrains-mono-fonts intel-one-mono-fonts fira-code-fonts \
        fontawesome-fonts-all libreoffice-opensymbol-fonts \
        sil-charis-fonts sil-andika-fonts

    install_group "terminal" \
        zsh fish starship zsh-autosuggestions zsh-syntax-highlighting \
        bash-completion fastfetch fira-code-fonts \
        zoxide fzf atuin \
        eza bat ripgrep fd-find btop chafa duf procs du-dust difftastic \
        hexyl pv \
        git-delta tealdeer just hyperfine tokei gitui onefetch glow \
        helix nushell \
        uv ruff \
        uutils-coreutils

    install_group "devops" \
        openssh-server sshpass \
        ansible-core gh git git-lfs jq yq ShellCheck \
        bind-utils htop iotop-c iperf3 lsof mtr ncdu net-tools nmap psmisc \
        socat netcat nss-tools strace sysstat tcpdump tmux tree whois curl \
        smartmontools rsync zip unzip 7zip \
        buildah skopeo podman-compose distrobox \
        nodejs nodejs-npm nodejs22 nodejs22-npm python3-pip

    install_group "integration" \
        fuse fuse3 fuse-common fuse-overlayfs fuse-sshfs ntfs-3g \
        qt6-qtwayland qt6-qtwayland-adwaita-decoration qt6ct \
        xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk \
        deepin-gtk-theme deepin-icon-theme \
        adw-gtk3-theme papirus-icon-theme gtk-murrine-engine dconf

    # Codecs replace Fedora's patent-free builds in the same transaction, so
    # this group alone is allowed to erase packages.
    log ""
    log "==> codecs (RPM Fusion, may replace Fedora's freeworld packages)"
    if dnf install -y --skip-unavailable --allowerasing --setopt=keepcache=True \
        libavcodec-freeworld gstreamer1-plugins-bad-freeworld \
        gstreamer1-plugins-ugly gstreamer1-plugin-openh264 ffmpeg \
        mesa-va-drivers-freeworld libva-intel-media-driver; then
        log "    codecs: ok"
    else
        warn "codecs: some packages could not be installed"
        FAILED_GROUPS+=("codecs")
    fi

    install_group "virtualization" \
        libvirt libvirt-nss virt-install virt-manager qemu-kvm swtpm \
        edk2-ovmf dnsmasq

    install_group "gaming" \
        steam gamemode gamescope mangohud vulkan-tools 7zip

    install_group "cockpit" \
        cockpit-ws cockpit-bridge cockpit-system cockpit-machines \
        cockpit-networkmanager cockpit-ostree cockpit-podman \
        cockpit-selinux cockpit-storaged cockpit-files cockpit-packagekit

    # Universal Blue's device and libvirt packages come from their COPR, the
    # only third-party repository the image uses besides RPM Fusion.
    log ""
    log "==> universal-blue (ublue-os/packages COPR)"
    if dnf -y copr enable ublue-os/packages >/dev/null 2>&1; then
        install_group "universal-blue" \
            ublue-os-udev-rules ublue-os-libvirt-workarounds
    else
        warn "could not enable the ublue-os/packages COPR; skipping its two packages"
        FAILED_GROUPS+=("universal-blue")
    fi
}

# ─── 2. Configuration files ──────────────────────────────────────────────────
#
# files/system/ is the image payload: /etc/sway/config.d, /etc/xdg/waybar,
# wallpapers, /usr/bin/floatfin, /usr/libexec/floatfin, shell integration. The
# branding, pixmap and plymouth trees are excluded.

copy_payload() {
    log ""
    log "Installing Floatfin's configuration files"

    mkdir -p "$BACKUP_DIR"

    local listing
    listing="$(cd "$SYS_ROOT" && find . \( -path './usr/share/pixmaps' -o -path './usr/share/plymouth' \) -prune -o -type f -print)"

    # Back up every file this is about to overwrite.
    local rel
    while IFS= read -r rel; do
        rel="${rel#./}"
        if [[ -e "/$rel" ]]; then
            mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
            cp -a "/$rel" "$BACKUP_DIR/$rel"
        fi
    done <<<"$listing"

    tar -C "$SYS_ROOT" \
        --exclude='./usr/share/pixmaps' \
        --exclude='./usr/share/plymouth' \
        --exclude='./usr/share/floatfin/logo.ansi' \
        --exclude='./usr/share/floatfin/ascii.txt' \
        -cf - . | tar -C / -xpf -

    # Make sure the entry points are executable.
    chmod 755 /usr/bin/floatfin
    chmod 755 /usr/libexec/floatfin/menu \
        /usr/libexec/floatfin/dock-start \
        /usr/libexec/floatfin/trash-state \
        /usr/libexec/floatfin/sway-menu \
        /usr/libexec/floatfin/toggle-waybar \
        /usr/libexec/floatfin/set-default-shell \
        /usr/libexec/floatfin/drawer

    # /etc/fastfetch/config.jsonc is a link to the shipped card, so a rewrite of
    # the card below also updates what plain `fastfetch` prints.
    if [[ -L /etc/fastfetch/config.jsonc && ! -e /etc/fastfetch/config.jsonc ]]; then
        warn "the fastfetch default points at a missing file; removing the link"
        rm -f /etc/fastfetch/config.jsonc
    fi

    # The wallpaper collection is installed from the repository itself, so the
    # session, swaylock and the greeter read real local files.
    install -d -m 755 /usr/share/backgrounds/floatfin
    log "    wallpapers in /usr/share/backgrounds/floatfin:"
    find /usr/share/backgrounds/floatfin -maxdepth 1 -type f -printf '      %f\n' | sort

    # The login card referenced the brand logo, which is not installed (the
    # logo is branding). Keep the card, drop the logo.
    if [[ -f /usr/share/floatfin/fastfetch.jsonc ]]; then
        python3 - /usr/share/floatfin/fastfetch.jsonc <<'PY'
import json
import re
import sys

path = sys.argv[1]
with open(path, encoding="UTF-8") as handle:
    text = handle.read()
# Strip the // comments fastfetch's JSONC allows, then rewrite the logo block.
stripped = re.sub(r"^\s*//.*$", "", text, flags=re.M)
config = json.loads(stripped)
config["logo"] = {"type": "none", "padding": {"left": 1, "right": 2}}
with open(path, "w", encoding="UTF-8") as handle:
    json.dump(config, handle, indent=4, ensure_ascii=False)
    handle.write("\n")
PY
        log "    fastfetch login card set to text-only (no brand logo)"
    fi

    log "    backups of replaced files: $BACKUP_DIR"
}

# ─── 3. Post-install wiring ──────────────────────────────────────────────────
#
# Mirrors recipes/features/overrides.yml and the two shell snippets that a
# BlueBuild module would normally run.

unit_exists() {
    [[ -e "/usr/lib/systemd/system/$1" || -e "/etc/systemd/system/$1" ]]
}

enable_unit() {
    if unit_exists "$1"; then
        systemctl enable "$1" >/dev/null 2>&1 || warn "could not enable $1"
    else
        log "    $1 not present, skipped"
    fi
}

disable_unit() {
    if unit_exists "$1"; then
        systemctl disable "$1" >/dev/null 2>&1 || true
    fi
}

post_install() {
    log ""
    log "Wiring the session, shells and services"

    # Fish is the login shell the image ships (recipe: terminal.yml). Existing
    # accounts are switched here, which is the same script the first-boot unit
    # runs; it leaves keep-shell accounts and non-login shells alone.
    if [[ -x /usr/libexec/floatfin/set-default-shell ]]; then
        /usr/libexec/floatfin/set-default-shell || warn "could not set fish as the default shell"
    else
        warn "set-default-shell is missing; users keep their current shell"
    fi

    # zsh integration has to be sourced outside Fedora's `emulate -L ksh`
    # profile.d loop (recipe: terminal.yml).
    if [[ -f /etc/zshrc ]] && ! grep -q 'floatfin.zsh' /etc/zshrc; then
        {
            printf '\n# Floatfin zsh integration (native options, outside the profile.d loop)\n'
            printf 'if [ -r /etc/zsh/floatfin.zsh ]; then\n'
            printf '    . /etc/zsh/floatfin.zsh\n'
            printf 'fi\n'
        } >>/etc/zshrc
        log "    zsh integration added to /etc/zshrc"
    fi

    # Desktop theme: Deepin's GTK and icon themes become the defaults, with
    # Adwaita/Papirus kept as the fallback when a package is missing.
    bash "$REPO_DIR/files/scripts/set-default-theme.sh" || warn "set-default-theme.sh failed"

    # Identity, MOTD cleanup, service trimming and the greeter wallpaper.
    bash "$REPO_DIR/files/scripts/clean-base-motd.sh" || warn "clean-base-motd.sh failed"
    bash "$REPO_DIR/files/scripts/optimize-sway.sh" || warn "optimize-sway.sh failed"
    bash "$REPO_DIR/files/scripts/set-sddm-theme.sh" || warn "set-sddm-theme.sh failed"

    # Service policy from overrides.yml, guarded so a missing unit is harmless.
    for unit in sshd.socket podman.socket cockpit.socket \
        rpm-ostreed-automatic.timer flatpak-system-update.timer \
        flatpak-appstream-refresh.service fstrim.timer bluetooth.service \
        floatfin-set-shell.service; do
        enable_unit "$unit"
    done
    for unit in NetworkManager-wait-online.service tailscaled.service \
        docker.service docker.socket; do
        disable_unit "$unit"
    done

    systemctl set-default graphical.target >/dev/null 2>&1 \
        || warn "could not set the default systemd target"

    # Virtualization sockets, as recipes/features/virtualization.yml does.
    if [[ -e /usr/lib/systemd/system/virtqemud.socket ]]; then
        systemctl enable virtqemud.socket virtnetworkd.socket virtstoraged.socket \
            >/dev/null 2>&1 || true
    elif [[ -e /usr/lib/systemd/system/libvirtd.socket ]]; then
        systemctl enable libvirtd.socket >/dev/null 2>&1 || true
    fi

    # Kernel tuning and the journal cap are read from the copied drop-ins.
    sysctl --system >/dev/null 2>&1 || warn "sysctl --system reported a problem"
    systemctl daemon-reload

    # Compile the system dconf defaults (the Deepin GTK theme and the bloom
    # icons that the dock and the drawer read), then refresh the caches the new
    # theme, icons and desktop files depend on.
    if command -v dconf >/dev/null 2>&1; then
        dconf update >/dev/null 2>&1 || warn "dconf update failed"
    else
        warn "dconf is not installed; forked GTK apps may keep the Adwaita icons"
    fi
    update-desktop-database -q /usr/share/applications >/dev/null 2>&1 || true
    update-mime-database /usr/share/mime >/dev/null 2>&1 || true
    for icon_theme in bloom-dark bloom bloom-classic Sea Papirus-Dark Adwaita; do
        gtk-update-icon-cache -q -f -t "/usr/share/icons/$icon_theme" >/dev/null 2>&1 || true
    done
    command -v xdg-user-dirs-update >/dev/null 2>&1 && xdg-user-dirs-update >/dev/null 2>&1 || true

    # Validate the merged Sway configuration and every keybinding target.
    log ""
    log "Validating the Sway configuration"
    if bash "$REPO_DIR/files/scripts/check-sway-config.sh"; then
        log "    Sway config: ok"
    else
        warn "Sway config validation reported problems (see above)"
        FAILED_GROUPS+=("sway-config-check")
    fi
}

summary() {
    log ""
    log "──────────────────────────────────────────────────────────────"
    if ((${#FAILED_GROUPS[@]} == 0)); then
        log "Floatfin applied. Log out and back in (or restart Sway) to see it."
    else
        log "Floatfin applied, with these groups needing a look:"
        printf '  - %s\n' "${FAILED_GROUPS[@]}"
    fi
    log ""
    log "Next: reload Sway (Super+Shift+c) or log out and back in."
    log "Then try: floatfin wallpaper list ; floatfin keyboard show ; floatfin sway show"
    log "──────────────────────────────────────────────────────────────"
}

main() {
    require_root

    case "$STAGE" in
        all) install_packages; copy_payload; post_install ;;
        packages) install_packages ;;
        files) copy_payload ;;
        post) post_install ;;
        *) die "unknown stage '$STAGE' (all, packages, files, post)" ;;
    esac

    summary
}

main "$@"
