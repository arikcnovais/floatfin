# shellcheck shell=sh
# Authorised-use reminder on a team tag.
#
# The tag is a real toolset, not a theme. Say so once per boot, in one line,
# after the login card: enough that a new user cannot miss it, short enough
# that it does not become noise that gets ignored.
#
# `yogurt lab rules` prints the full notice at any time.

case $- in
    *i*) ;;
    *) return 0 ;;
esac

[ -r /etc/floatblue/team ] || return 0

marker_dir="${XDG_RUNTIME_DIR:-/tmp}"
marker="${marker_dir}/floatblue-authorized-use-${USER:-user}"
[ -e "$marker" ] && return 0
: >"$marker" 2>/dev/null || true

team="$(cat /etc/floatblue/team 2>/dev/null || echo team)"
printf '\n'
printf 'Floatblue %s toolset: for systems you own or are authorised to test.\n' "$team"
printf 'Read `yogurt lab rules` before the first scan. This is not a toy.\n'
printf '\n'
