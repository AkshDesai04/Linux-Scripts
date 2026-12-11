#!/usr/bin/env bash
# Shared logging, messaging and small utility helpers.
# Sourced by main.sh; not meant to be executed directly.

# --- Colours (disabled when stdout is not a terminal or NO_COLOR is set) ---

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_RESET=$'\e[0m' C_BOLD=$'\e[1m' C_DIM=$'\e[2m'
    C_RED=$'\e[31m' C_GREEN=$'\e[32m' C_YELLOW=$'\e[33m' C_BLUE=$'\e[34m' C_CYAN=$'\e[36m'
else
    C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_BLUE='' C_CYAN=''
fi

# --- Messaging ---

info()    { printf '%s\n' "${C_BLUE}::${C_RESET} $*"; }
ok()      { printf '%s\n' "${C_GREEN}ok${C_RESET} $*"; }
warn()    { printf '%s\n' "${C_YELLOW}warning:${C_RESET} $*" >&2; }
error()   { printf '%s\n' "${C_RED}error:${C_RESET} $*" >&2; }
die()     { error "$*"; exit 1; }
heading() { printf '\n%s\n' "${C_BOLD}${C_CYAN}== $* ==${C_RESET}"; }
step()    { printf '%s\n' "${C_BOLD}--- $* ---${C_RESET}"; }

# note <message>
# Records something the user should read once everything has finished
# (for example "log out to use Docker without sudo"). Components run in
# subshells, so notes go to a file rather than a variable.
note() {
    [[ -n "${NOTES_FILE:-}" ]] && printf '%s\n' "$*" >> "$NOTES_FILE"
    info "$*"
}

# try <command...>
# Runs a non-essential command: a failure is reported but does not fail the
# component that called it.
try() {
    "$@" || { warn "non-fatal: '$*' failed (exit $?)"; return 0; }
}

# have <command>  — true when the command is on PATH.
# Under WSL, Windows programs leak into PATH via /mnt/<drive>; those do not
# count as installed on the Linux side.
have() {
    local path
    path=$(command -v "$1" 2> /dev/null) || return 1
    if (( ${SYS_IS_WSL:-0} )) && [[ "$path" == /mnt/* ]]; then
        return 1
    fi
    return 0
}

# in_list <needle> <item...>  — true when needle equals one of the items.
in_list() {
    local needle=$1 item
    shift
    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    return 1
}

# format_duration <seconds>  — prints e.g. "4m 07s".
format_duration() {
    printf '%dm %02ds' $(( $1 / 60 )) $(( $1 % 60 ))
}

# bashrc_add <marker> <line>
# Appends a line to ~/.bashrc once; the marker comment makes it idempotent.
bashrc_add() {
    local marker="# linux-setup: $1" line=$2 rc="$HOME/.bashrc"
    touch "$rc"
    grep -qF "$marker" "$rc" && return 0
    printf '\n%s\n%s\n' "$marker" "$line" >> "$rc"
}

# ensure_local_bin  — makes ~/.local/bin exist and be on PATH for this run.
ensure_local_bin() {
    mkdir -p "$HOME/.local/bin"
    case ":$PATH:" in
        *":$HOME/.local/bin:"*) ;;
        *) export PATH="$HOME/.local/bin:$PATH" ;;
    esac
}
