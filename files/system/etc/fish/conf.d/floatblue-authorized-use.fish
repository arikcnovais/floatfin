# Authorised-use reminder on a team tag (fish version of the profile.d file).
#
# fish is the login shell, so the POSIX profile.d snippet never runs here. Keep
# the wording in sync with /etc/profile.d/floatblue-authorized-use.sh.

status is-interactive; or return
test -r /etc/floatblue/team; or return

set -l marker_dir "$XDG_RUNTIME_DIR"
if test -z "$marker_dir"
    set marker_dir /tmp
end
set -l marker "$marker_dir/floatblue-authorized-use-$USER"
test -e "$marker"; and return

touch "$marker" 2>/dev/null
set -l team (cat /etc/floatblue/team 2>/dev/null; or echo team)
printf '\n'
printf 'Floatblue %s toolset: for systems you own or are authorised to test.\n' "$team"
printf 'Read `yogurt lab rules` before the first scan. This is not a toy.\n'
printf '\n'
