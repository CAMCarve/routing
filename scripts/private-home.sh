# Sourced by ci.sh and check.sh, from inside solidcraft/: give SolidCraft's tests a private, empty
# home folder while Cargo and rustup keep the real toolchain and download cache, and run at full
# speed.
#
# SolidCraft finds its per-user data (installed plugins, grants, recovery files, settings) under
# $HOME (`~/Library/Application Support/SolidCraft` on macOS), and some of its tests read it. On
# this machine that folder holds the owner's real SolidCraft and its plugins, which makes the
# icon, toolbar and assistant-listing tests fail and lets tests touch the owner's data.
#
# CARGO_HOME and RUSTUP_HOME must keep pointing at the real folders: with only HOME changed,
# rustup installs the whole toolchain again and Cargo downloads every crate again into the empty
# folder, which costs minutes and about 570 MB per run.
#
# Sets `ci_home` (removed on exit), and `branch` (the branch name with `/` as `-`).

real_home=$HOME
export CARGO_HOME="${CARGO_HOME:-$real_home/.cargo}"
export RUSTUP_HOME="${RUSTUP_HOME:-$real_home/.rustup}"
export PATH="$CARGO_HOME/bin:$PATH"
# Never install a toolchain into a private home by accident: fail instead.
export RUSTUP_AUTO_INSTALL=0
# Full speed (AGENTS.md section 5): no job limit, no nice. Except on GitHub's machines, where
# github-machine.sh sets a limit the memory can hold: without it two of them died (#43).
[ "${GITHUB_ACTIONS:-}" = true ] || unset CARGO_BUILD_JOBS

# macOS leaves a trailing slash on TMPDIR; mktemp would then return a path with a double slash
# (`.../T//routing-ci-home.XXX`), and SolidCraft builds its cache paths two ways — one normalises,
# one concatenates — so tests comparing the two failed on that stray slash.
tmpbase="${TMPDIR:-/tmp}"
ci_home=$(mktemp -d "${tmpbase%/}/routing-ci-home.XXXXXX")
trap 'rm -rf "$ci_home"' EXIT
# git reads the identity from each repository's own config; this keeps git from complaining.
printf '[user]\n\tname = CAMCarve\n\temail = camcarve@users.noreply.github.com\n' >"$ci_home/.gitconfig"
unset XDG_DATA_HOME XDG_CONFIG_HOME XDG_CACHE_HOME

branch=$(git branch --show-current | tr '/' '-')
mkdir -p target

# One run per kind and branch at a time: a second run would share the log and fight over the
# build folder. `take_lock ci` or `take_lock check`; the lock goes when the script exits.
take_lock() {
    lock="target/$1-${branch:-detached}.lock"
    if ! mkdir "$lock" 2>/dev/null; then
        echo "$1: another $1 run on this branch is going (pid $(cat "$lock/pid" 2>/dev/null)); wait for it" >&2
        exit 2
    fi
    echo $$ >"$lock/pid"
    trap 'rm -rf "$ci_home" "$lock"' EXIT
}
