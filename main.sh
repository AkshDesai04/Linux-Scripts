#!/usr/bin/env bash
# Ubuntu workstation setup.
#
# Detects the machine, recommends what to install, lets you choose per
# category (or takes the recommendations with --auto) and then installs
# everything unattended. Run with --help for the options.

set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROGRAM=$(basename "$0")

if (( BASH_VERSINFO[0] < 4 )); then
    echo "error: bash 4 or newer is required" >&2
    exit 1
fi

# shellcheck source=lib/common.sh
. "$ROOT_DIR/lib/common.sh"
# shellcheck source=lib/detect.sh
. "$ROOT_DIR/lib/detect.sh"
# shellcheck source=lib/pkg.sh
. "$ROOT_DIR/lib/pkg.sh"
# shellcheck source=lib/components.sh
. "$ROOT_DIR/lib/components.sh"
# shellcheck source=lib/run.sh
. "$ROOT_DIR/lib/run.sh"

usage() {
    cat << EOF
Usage: $PROGRAM [options]

Sets up an Ubuntu machine: system tools, languages, IDEs, databases, cloud
CLIs, desktop apps and GNOME preferences.

With no options it asks one question per category, shows the plan, then
installs everything without further prompts.

Selection:
  -a, --auto         No questions: install everything recommended for this machine
      --all          No questions: install everything this machine supports
      --only LIST    Install only these components/categories (comma-separated)
      --skip LIST    Leave out these components/categories (comma-separated)

Behaviour:
  -n, --dry-run      Show what would be installed and exit
  -l, --list         List all components with their status and exit
      --reboot       Reboot when finished (default with --auto: no reboot)
      --no-reboot    Never reboot or ask about it
  -h, --help         Show this help

Examples:
  $PROGRAM                          interactive
  $PROGRAM --auto --skip creative   unattended, without the creative apps
  $PROGRAM --only docker,languages  just Docker and the language toolchains
  $PROGRAM --auto --dry-run         preview the recommended set

Personal settings (GitHub avatar, wallpaper, GNOME extensions) live in config.sh.
EOF
}

# --- Arguments ---

MODE=interactive   # interactive | auto | all
ONLY='' SKIP=''
DRY_RUN=0 LIST_ONLY=0
REBOOT=default     # default | yes | no

while (( $# )); do
    case "$1" in
        -a | --auto) MODE=auto ;;
        --all) MODE=all ;;
        --only) [[ $# -ge 2 ]] || die '--only needs a value'; ONLY+="${ONLY:+,}$2"; shift ;;
        --only=*) ONLY+="${ONLY:+,}${1#*=}" ;;
        --skip) [[ $# -ge 2 ]] || die '--skip needs a value'; SKIP+="${SKIP:+,}$2"; shift ;;
        --skip=*) SKIP+="${SKIP:+,}${1#*=}" ;;
        -n | --dry-run) DRY_RUN=1 ;;
        -l | --list) LIST_ONLY=1 ;;
        --reboot) REBOOT=yes ;;
        --no-reboot) REBOOT=no ;;
        -h | --help) usage; exit 0 ;;
        *) error "unknown option: $1"; echo "Try '$PROGRAM --help'." >&2; exit 2 ;;
    esac
    shift
done

# --- Load configuration and modules ---

# shellcheck source=config.sh
. "$ROOT_DIR/config.sh"

detect_system

for module in "$ROOT_DIR"/modules/*.sh; do
    # shellcheck disable=SC1090
    . "$module"
done
unset module

evaluate_components

if (( LIST_ONLY )); then
    print_system_summary
    echo
    list_components
    exit 0
fi

# --- Checks ---

(( DRY_RUN )) || preflight_checks

if [[ "$MODE" == interactive && -z "$ONLY" && ! -t 0 ]]; then
    die 'No terminal to ask questions on. Use --auto (or --all / --only) for unattended runs.'
fi

# --- Selection ---

printf '%s\n' "${C_BOLD}Ubuntu workstation setup${C_RESET}"
print_system_summary

if [[ -n "$ONLY" ]]; then
    select_only "$ONLY"
elif [[ "$MODE" == auto ]]; then
    select_recommended
elif [[ "$MODE" == all ]]; then
    select_all
else
    echo
    echo 'Choose what to install, one category at a time. Nothing is installed'
    echo 'until you have answered every question and confirmed the plan.'
    select_interactive
fi

[[ -n "$SKIP" ]] && deselect "$SKIP"
resolve_requirements
print_selection

if (( ${#PLAN[@]} == 0 )); then
    info 'Nothing to do.'
    exit 0
fi

if (( DRY_RUN )); then
    info 'Dry run: nothing was installed.'
    exit 0
fi

if [[ "$MODE" == interactive && -t 0 ]]; then
    echo
    ask 'Start the installation? [Y/n]' yn y
    [[ "$REPLY" == y ]] || { info 'Cancelled.'; exit 0; }
fi

# --- Run ---

RUN_START=$SECONDS
STATE_DIR=$(mktemp -d "${TMPDIR:-/tmp}/linux-setup.XXXXXX") || die 'cannot create a temporary directory'
chmod 755 "$STATE_DIR"
NOTES_FILE="$STATE_DIR/notes"
: > "$NOTES_FILE"

LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/linux-setup"
mkdir -p "$LOG_DIR" || die "cannot create $LOG_DIR"
LOG_FILE="$LOG_DIR/setup-$(date +%Y%m%d-%H%M%S).log"
printf 'linux-setup started %s on %s (%s)\n' "$(date)" "$SYS_OS_NAME" "$SYS_ARCH" > "$LOG_FILE"

cleanup() {
    stop_sudo_session
    [[ -n "${STATE_DIR:-}" ]] && rm -rf "$STATE_DIR"
}
trap cleanup EXIT
trap 'echo; error "interrupted"; exit 130' INT TERM

start_sudo_session

# Bootstrap: the tools the installers themselves rely on.
heading 'Preparing'
bootstrap=()
have curl || bootstrap+=(curl)
have gpg || bootstrap+=(gnupg)
pkg_installed ca-certificates || bootstrap+=(ca-certificates)
if (( ${#bootstrap[@]} )); then
    apt_install "${bootstrap[@]}" || die 'could not install the basic tools (curl, gnupg, ca-certificates)'
fi
ok 'ready'

run_plan
print_summary

if (( ${#RESULT_OK[@]} )); then
    case "$REBOOT" in
        yes) maybe_reboot yes ;;
        no) ;;
        default)
            if [[ "$MODE" == interactive && -t 0 ]]; then
                echo
                maybe_reboot ask
            else
                info 'Reboot (or log out and back in) to apply group and desktop changes.'
            fi
            ;;
    esac
fi

(( ${#RESULT_FAILED[@]} == 0 ))
