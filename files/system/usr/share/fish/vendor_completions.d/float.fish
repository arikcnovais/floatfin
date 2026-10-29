# fish completion for float(1) — installed in vendor_completions.d, so it is
# picked up automatically by every fish session.

set -l float_commands status verify rebase rollback update doctor gaming latency sky shell integration fuse budgie fetch help version

# Wallpaper names offered by `float sky wallpaper`.
function __float_wallpapers
    for f in (path filter -f /usr/share/backgrounds/floatfin/*)
        string replace -r '\.[^.]*$' '' -- (path basename $f)
    end
end

complete -c float -f
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "status" -d "Status summary (image, updates, failed units)"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "verify" -d "Cosign verification with the installed key"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "rebase" -d "Switch to another image, signature enforced"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "rollback" -d "Boot the previous deployment"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "update" -d "Download and stage the next image, then offer a reboot"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "doctor" -d "Degradation report vs the stock image"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "gaming" -d "Launch options and installed gaming tools"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "latency" -d "Latency/frametime/boot-time harness"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "sky" -d "Sky Shell presets, wallpapers, accent, focus"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "shell" -d "Default shell and alias layer"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "integration" -d "GTK, Qt, portals and FUSE status"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "fuse" -d "Mount and unmount FUSE filesystems"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "budgie" -d "Budgie theme, icons and session status"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "fetch" -d "Show the fox fastfetch banner"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "help" -d "Show the command list"
complete -c float -n "not __fish_seen_subcommand_from $float_commands" \
    -a "version" -d "Print the edition and CLI version"

# --- sky ------------------------------------------------------------------
complete -c float -n "__fish_seen_subcommand_from sky; and not __fish_seen_subcommand_from status list set wallpaper accent dark light random focus reset help" \
    -a "status list set wallpaper accent dark light random focus reset help"
complete -c float -n "__fish_seen_subcommand_from sky; and __fish_seen_subcommand_from set preset" \
    -a "floating outset tree adventure firewatch anime" -d "preset"
complete -c float -n "__fish_seen_subcommand_from sky; and __fish_seen_subcommand_from accent color colour" \
    -a "blue teal green yellow orange red pink purple slate"
complete -c float -n "__fish_seen_subcommand_from sky; and __fish_seen_subcommand_from focus quiet" \
    -a "on off toggle"
complete -c float -n "__fish_seen_subcommand_from sky; and __fish_seen_subcommand_from wallpaper wall" \
    -a "(__float_wallpapers)"

# --- shell ----------------------------------------------------------------
complete -c float -n "__fish_seen_subcommand_from shell; and not __fish_seen_subcommand_from status set list aliases" \
    -a "status set list aliases"
complete -c float -n "__fish_seen_subcommand_from shell; and __fish_seen_subcommand_from set" \
    -a "bash zsh fish"
complete -c float -n "__fish_seen_subcommand_from shell; and __fish_seen_subcommand_from aliases" \
    -a "on off"

# --- integration ----------------------------------------------------------
complete -c float -n "__fish_seen_subcommand_from integration; and not __fish_seen_subcommand_from status qt portals fuse" \
    -a "status qt portals fuse"

# --- fuse -----------------------------------------------------------------
complete -c float -n "__fish_seen_subcommand_from fuse; and not __fish_seen_subcommand_from status mount unmount" \
    -a "status mount unmount"
complete -c float -n "__fish_seen_subcommand_from fuse; and __fish_seen_subcommand_from unmount" \
    -a "(__fish_complete_directories)"

# --- budgie ---------------------------------------------------------------
complete -c float -n "__fish_seen_subcommand_from budgie; and not __fish_seen_subcommand_from status dark light theme icons" \
    -a "status dark light theme icons"
complete -c float -n "__fish_seen_subcommand_from budgie; and __fish_seen_subcommand_from icons" \
    -a "papirus papirus-dark papirus-light adwaita"

# --- rebase ---------------------------------------------------------------
complete -c float -n "__fish_seen_subcommand_from rebase" \
    -a "gts stable latest budgie silverblue silverblue-gts" -d "image tag"
