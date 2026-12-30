#!/bin/bash
# chezmoi runs this before reading the dotfiles, so that one apply can use what
# signing in unlocks. Each step is skipped when already done, or when nobody
# answers in time; the next apply then asks only for what is still missing.
set -uo pipefail

answer_wait=${SIGN_IN_WAIT:-120}
sign_in_wait=${SIGN_IN_WAIT:-300}
bin=/opt/homebrew/bin
vault=pqlrv77xli2niyx5vixpu5ljvi
private_files=(
    ".env.local|dotfiles: .env.local"
    ".gitconfig.local|dotfiles: .gitconfig.local"
    ".tmux/bootstrap.sh|dotfiles: tmux bootstrap.sh"
)

case ${CHEZMOI_COMMAND:-} in apply | init | update) ;; *) exit 0 ;; esac
case " ${CHEZMOI_ARGS:-} " in *" --dry-run "* | *" -n "*) exit 0 ;; esac

github_done() { "$bin/gh" auth token --user florsluis >/dev/null 2>&1; }
missing_files() {
    local entry
    for entry in "${private_files[@]}"; do [ -e "$HOME/${entry%%|*}" ] || echo "$entry"; done
}
github_done && [ -z "$(missing_files)" ] && exit 0

# Without a terminal there is nobody to ask.
{ exec 3<>/dev/tty; } 2>/dev/null || exit 0
say() { echo "$@" >&3; }
ask() { # question, seconds to wait
    local reply wait=${2:-$answer_wait}
    printf '%s\n  Return to continue, s to skip (skips itself after %s seconds): ' "$1" "$wait" >&3
    if ! read -r -t "$wait" reply <&3; then say; say "  No answer, so skipped."; return 1; fi
    [ "$reply" != s ]
}
limit() { perl -e 'alarm shift; exec @ARGV' "$sign_in_wait" "$@"; }

if [ ! -x "$bin/brew" ]; then
    ask "Sign in to the App Store so its apps can install." && open -a "App Store" &&
        ask "Continue once you are signed in to the App Store." "$sign_in_wait"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" <&3 >&3 2>&3
fi
[ -x "$bin/brew" ] || { say "Homebrew is missing, so signing in has to wait for the next apply."; exit 0; }
eval "$("$bin/brew" shellenv)"
skipped=()

if ! github_done; then
    [ -x "$bin/gh" ] || brew install gh >&3 2>&3
    terminal=$(stty -g <&3)
    ask "Sign in to GitHub as florsluis, to get your private skills." &&
        limit gh auth login --hostname github.com --git-protocol https --web <&3 >&3 2>&3
    stty "$terminal" <&3
    github_done || skipped+=("GitHub")
fi

fetch() { # home path, 1Password title
    local target=$HOME/$1 part
    mkdir -p "$(dirname "$target")"
    part=$(mktemp "$target.XXXXXX") || return 1
    if limit op document get "$2" --account my.1password.com --vault "$vault" </dev/null >"$part" 2>/dev/null && [ -s "$part" ]; then
        mv "$part" "$target"
    else
        rm -f "$part"
        return 1
    fi
}
fetch_missing() {
    local entry
    while IFS= read -r entry; do
        [ -z "$entry" ] || fetch "${entry%%|*}" "${entry#*|}" || return 1
    done <<<"$(missing_files)"
}
if [ -n "$(missing_files)" ]; then
    [ -d "/Applications/1Password.app" ] || brew install --cask 1password >&3 2>&3
    [ -x "$bin/op" ] || brew install --cask 1password-cli >&3 2>&3
    if ask "Get your private files from 1Password."; then
        until fetch_missing; do
            ask "Couldn't get every file. Sign in to the 1Password app, and turn on
Settings > Developer > Integrate with 1Password CLI." "$sign_in_wait" || break
        done
    fi
    [ -z "$(missing_files)" ] || skipped+=("1Password")
fi

[ ${#skipped[@]} -eq 0 ] || say "Skipped: ${skipped[*]}. Run 'chezmoi apply' to be asked again."
exit 0
