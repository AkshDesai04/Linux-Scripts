#!/usr/bin/env bash
# Executes the selected components and reports the outcome.

RESULT_OK=()
RESULT_FAILED=()
SUDO_KEEPALIVE_PID=''

# start_sudo_session
# Asks for the password once and keeps the timestamp fresh so that a long
# unattended run never stops at a password prompt.
start_sudo_session() {
    info 'Administrator rights are needed; you may be asked for your password.'
    sudo -v || die 'could not obtain sudo rights'
    (
        while kill -0 "$$" 2> /dev/null; do
            sudo -n true 2> /dev/null || exit
            sleep 50
        done
    ) &
    SUDO_KEEPALIVE_PID=$!
}

stop_sudo_session() {
    [[ -n "$SUDO_KEEPALIVE_PID" ]] && kill "$SUDO_KEEPALIVE_PID" 2> /dev/null
    SUDO_KEEPALIVE_PID=''
    return 0
}

# run_component <id> <position> <total>
# Runs install_<id> in an isolated subshell: `set -e` makes the first failing
# command fail the component, stdin is closed so nothing can block on a
# prompt, and output is mirrored to the log without colour codes.
run_component() {
    local id=$1 start=$SECONDS rc
    heading "[$2/$3] $id — ${COMP_DESC[$id]}"
    (
        # No pipefail on purpose: helpers use `producer | grep -q`, where an
        # early grep exit would otherwise be reported as a failure.
        set -e
        ensure_local_bin
        "install_$id"
    ) < /dev/null 2>&1 | tee >(sed -u 's/\x1b\[[0-9;]*m//g' >> "$LOG_FILE")
    rc=${PIPESTATUS[0]}

    local took
    took=$(format_duration $(( SECONDS - start )))
    if (( rc == 0 )); then
        ok "$id ($took)"
        RESULT_OK+=("$id")
    else
        error "$id failed after $took (exit $rc) — continuing with the rest"
        RESULT_FAILED+=("$id")
    fi
    printf '[%s] %s: exit %d\n' "$(date +%T)" "$id" "$rc" >> "$LOG_FILE"
}

run_plan() {
    local i=0 id total=${#PLAN[@]}
    for id in "${PLAN[@]}"; do
        i=$(( i + 1 ))
        run_component "$id" "$i" "$total"
    done
}

print_summary() {
    local id
    heading 'Summary'
    printf '  %sInstalled:%s %d\n' "$C_GREEN" "$C_RESET" "${#RESULT_OK[@]}"
    if (( ${#RESULT_FAILED[@]} )); then
        printf '  %sFailed:%s    %d\n' "$C_RED" "$C_RESET" "${#RESULT_FAILED[@]}"
        for id in "${RESULT_FAILED[@]}"; do
            printf '    - %s (%s)\n' "$id" "${COMP_DESC[$id]}"
        done
        local joined
        joined=$(IFS=,; echo "${RESULT_FAILED[*]}")
        printf '  Retry just those with: %s --only %s\n' "$0" "$joined"
    fi
    printf '  Total time: %s\n' "$(format_duration $(( SECONDS - RUN_START )))"
    printf '  Full log:   %s\n' "$LOG_FILE"

    if [[ -s "$NOTES_FILE" ]]; then
        heading 'Things to know'
        sort -u "$NOTES_FILE" | sed 's/^/  - /'
    fi
}

# maybe_reboot <mode>   mode: ask | yes | no
maybe_reboot() {
    case "$1" in
        no) return 0 ;;
        ask)
            ask 'Reboot now to apply everything? [y/N]' yn n
            [[ "$REPLY" == y ]] || { info 'Remember to reboot (or at least log out and back in) later.'; return 0; }
            ;;
        yes)
            local i
            echo 'Rebooting in 15 seconds — press Ctrl+C to cancel.'
            for (( i = 15; i > 0; i-- )); do
                printf '\r  %2d ' "$i"
                sleep 1
            done
            echo
            ;;
    esac
    sudo reboot
}
