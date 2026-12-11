#!/usr/bin/env bash
# Component registry, recommendation engine and selection (interactive or not).
#
# A module declares categories and components:
#
#   category  dev_env 'Development environment'
#   component docker on 'Docker Engine, Buildx and Compose' [requires=a,b]
#
# and provides hooks named after the component id:
#
#   install_<id>     (required) performs the installation; runs in a subshell
#                    with `set -e`, so any failing command fails the component.
#   installed_<id>   (optional) returns 0 when it is already present.
#   advise_<id>      (optional) adjusts the recommendation for this machine by
#                    calling unsupported / recommend / discourage or one of
#                    the need_* gates below.
#
# The second argument of `component` is the default: `on` (recommended) or
# `off` (optional, only installed when the user asks for it).

CAT_IDS=()
COMP_IDS=()
declare -A CAT_TITLE=() COMP_CAT=() COMP_DESC=() COMP_DEFAULT=() COMP_REQUIRES=()
declare -A COMP_STATE=() COMP_REASON=() SELECTED=()
CURRENT_CATEGORY=''

# --- Declaration ---

category() {
    CURRENT_CATEGORY=$1
    CAT_IDS+=("$1")
    CAT_TITLE[$1]=$2
}

component() {
    local id=$1 default=$2 desc=$3 arg
    shift 3
    [[ -n "$CURRENT_CATEGORY" ]] || die "component '$id' declared before any category"
    [[ -z "${COMP_CAT[$id]:-}" ]] || die "component '$id' declared twice"
    [[ "$default" == on || "$default" == off ]] || die "component '$id': default must be on or off"
    COMP_IDS+=("$id")
    COMP_CAT[$id]=$CURRENT_CATEGORY
    COMP_DESC[$id]=$desc
    COMP_DEFAULT[$id]=$default
    COMP_REQUIRES[$id]=''
    for arg in "$@"; do
        case "$arg" in
            requires=*) COMP_REQUIRES[$id]=${arg#requires=} ;;
            *) die "component '$id': unknown option '$arg'" ;;
        esac
    done
}

# apt_component <id> <on|off> <description> <package...>
# Shorthand for a component that is nothing more than a set of apt packages.
# Package arguments accept the same 'a|b' alternatives as apt_install.
apt_component() {
    local id=$1 default=$2 desc=$3
    shift 3
    component "$id" "$default" "$desc"
    local quoted
    printf -v quoted '%q ' "$@"
    eval "install_$id()   { apt_install $quoted; }"
    eval "installed_$id() { _all_pkgs_installed $quoted; }"
}

_all_pkgs_installed() {
    local spec choice found alternatives
    for spec in "$@"; do
        found=0
        IFS='|' read -r -a alternatives <<< "$spec"
        for choice in "${alternatives[@]}"; do
            pkg_installed "$choice" && { found=1; break; }
        done
        (( found )) || return 1
    done
    return 0
}

# --- Advice helpers (called from advise_<id> hooks) ---

_ADV_STATE='' _ADV_REASON=''

# unsupported <reason>  — cannot be installed on this machine. First call wins.
unsupported() {
    [[ "$_ADV_STATE" == unsupported ]] && return 0
    _ADV_STATE=unsupported _ADV_REASON=$1
}
# recommend <reason>  — turn an optional component on for this machine.
recommend() {
    [[ "$_ADV_STATE" == unsupported ]] && return 0
    _ADV_STATE=recommended _ADV_REASON=$1
}
# discourage <reason>  — turn a default-on component off for this machine.
discourage() {
    [[ "$_ADV_STATE" == unsupported ]] && return 0
    _ADV_STATE=optional _ADV_REASON=$1
}

need_gui() {
    if (( ! SYS_HAS_GUI )); then
        unsupported 'no desktop session detected'
    elif (( SYS_IS_WSL )); then
        discourage 'GUI app under WSL'
    fi
}
need_gnome()  { (( SYS_IS_GNOME )) || unsupported 'requires a running GNOME session'; }
need_snap()   { (( SYS_HAS_SNAP )) || unsupported 'requires snapd'; }
need_ubuntu() { (( SYS_IS_UBUNTU )) || unsupported 'Ubuntu only'; }
need_systemd() { (( SYS_HAS_SYSTEMD )) || unsupported 'requires systemd'; }
need_arch() {
    in_list "$SYS_ARCH" "$@" || unsupported "not available for $SYS_ARCH"
}
not_in_vm() {
    if (( SYS_IS_VM || SYS_IS_WSL || SYS_IS_CONTAINER )); then
        discourage "running inside $SYS_VIRT"
    fi
}

# --- Evaluation ---

# evaluate_components
# Decides the state of every component:
#   unsupported | installed | recommended | optional
evaluate_components() {
    local id
    for id in "${COMP_IDS[@]}"; do
        declare -F "install_$id" > /dev/null || die "component '$id' has no install_$id function"
        if [[ "${COMP_DEFAULT[$id]}" == on ]]; then
            _ADV_STATE=recommended
        else
            _ADV_STATE=optional
        fi
        _ADV_REASON=''
        if declare -F "advise_$id" > /dev/null; then
            "advise_$id"
        fi
        if [[ "$_ADV_STATE" != unsupported ]] && declare -F "installed_$id" > /dev/null &&
            "installed_$id" > /dev/null 2>&1; then
            _ADV_STATE=installed _ADV_REASON=''
        fi
        COMP_STATE[$id]=$_ADV_STATE
        COMP_REASON[$id]=$_ADV_REASON
    done
}

selectable() { [[ "${COMP_STATE[$1]}" == recommended || "${COMP_STATE[$1]}" == optional ]]; }

category_components() {
    local id
    for id in "${COMP_IDS[@]}"; do
        [[ "${COMP_CAT[$id]}" == "$1" ]] && echo "$id"
    done
    return 0
}

# --- Display ---

print_component_line() {
    local id=$1 mark colour tag=''
    case "${COMP_STATE[$id]}" in
        recommended) mark='[*]' colour=$C_GREEN ;;
        optional)    mark='[ ]' colour='' tag='optional' ;;
        installed)   mark='[=]' colour=$C_DIM tag='already installed' ;;
        unsupported) mark='[x]' colour=$C_DIM tag='unavailable' ;;
    esac
    if [[ -n "${COMP_REASON[$id]}" ]]; then
        tag="${tag:+$tag: }${COMP_REASON[$id]}"
    fi
    printf '  %s%s %-18s%s %s' "$colour" "$mark" "$id" "$C_RESET" "${COMP_DESC[$id]}"
    [[ -n "$tag" ]] && printf ' %s(%s)%s' "$C_DIM" "$tag" "$C_RESET"
    printf '\n'
}

print_category() {
    local cat=$1 id
    heading "${CAT_TITLE[$cat]}"
    while IFS= read -r id; do
        print_component_line "$id"
    done < <(category_components "$cat")
}

print_legend() {
    printf '%s\n' "${C_DIM}  [*] recommended   [ ] optional   [=] already installed   [x] unavailable here${C_RESET}"
}

list_components() {
    local cat
    print_legend
    for cat in "${CAT_IDS[@]}"; do
        print_category "$cat"
    done
}

# --- Selection ---

select_recommended() {
    local id
    for id in "${COMP_IDS[@]}"; do
        [[ "${COMP_STATE[$id]}" == recommended ]] && SELECTED[$id]=1
    done
    return 0
}

select_all() {
    local id
    for id in "${COMP_IDS[@]}"; do
        selectable "$id" && SELECTED[$id]=1
    done
    return 0
}

# expand_names <comma-separated ids or category ids>
# Fills the EXPANDED array with matching component ids; dies on unknown names.
# (Sets a variable instead of printing so that `die` runs in the main shell.)
expand_names() {
    local name names id
    EXPANDED=()
    IFS=',' read -r -a names <<< "$1"
    for name in "${names[@]}"; do
        [[ -n "$name" ]] || continue
        if [[ -n "${COMP_CAT[$name]:-}" ]]; then
            EXPANDED+=("$name")
        elif [[ -n "${CAT_TITLE[$name]:-}" ]]; then
            while IFS= read -r id; do
                EXPANDED+=("$id")
            done < <(category_components "$name")
        else
            die "unknown component or category: '$name' (see --list)"
        fi
    done
}

# select_only <names>  — explicit choice; reinstalls already-installed items.
select_only() {
    local id
    expand_names "$1"
    for id in "${EXPANDED[@]}"; do
        if [[ "${COMP_STATE[$id]}" == unsupported ]]; then
            warn "skipping $id: ${COMP_REASON[$id]}"
        else
            SELECTED[$id]=1
        fi
    done
}

deselect() {
    local id
    expand_names "$1"
    for id in "${EXPANDED[@]}"; do
        unset "SELECTED[$id]"
    done
}

# ask <prompt> <valid-chars> <default-char>  — single-letter question.
# Sets REPLY to the lowercase answer.
ask() {
    local prompt=$1 valid=$2 default=$3 answer
    while true; do
        read -r -p "$prompt " answer || die 'input closed; aborting (use --auto for unattended runs)'
        answer=${answer,,}
        answer=${answer:0:1}
        answer=${answer:-$default}
        if [[ -n "$answer" && "$valid" == *"$answer"* ]]; then
            REPLY=$answer
            return 0
        fi
        echo "  Please answer one of: $(sed 's/./& /g' <<< "$valid")"
    done
}

# select_interactive  — one question per category, optional per-item drill-down.
select_interactive() {
    local cat id ids n_rec n_sel
    print_legend
    for cat in "${CAT_IDS[@]}"; do
        print_category "$cat"
        mapfile -t ids < <(category_components "$cat")
        n_rec=0 n_sel=0
        for id in "${ids[@]}"; do
            [[ "${COMP_STATE[$id]}" == recommended ]] && n_rec=$(( n_rec + 1 ))
            selectable "$id" && n_sel=$(( n_sel + 1 ))
        done

        if (( n_sel == 0 )); then
            info 'Nothing to install here.'
            continue
        fi

        if (( n_rec > 0 )); then
            ask "Install? [Y]es (recommended: $n_rec) / [a]ll ($n_sel) / [n]o / [c]hoose each:" yanc y
        else
            ask "Nothing recommended here. Install? [a]ll ($n_sel) / [N]o / [c]hoose each:" yanc n
            # With nothing recommended, a plain "y" can only mean "all".
            [[ "$REPLY" == y ]] && REPLY=a
        fi

        case "$REPLY" in
            y) for id in "${ids[@]}"; do
                   [[ "${COMP_STATE[$id]}" == recommended ]] && SELECTED[$id]=1
               done ;;
            a) for id in "${ids[@]}"; do
                   selectable "$id" && SELECTED[$id]=1
               done ;;
            c) for id in "${ids[@]}"; do
                   selectable "$id" || continue
                   if [[ "${COMP_STATE[$id]}" == recommended ]]; then
                       ask "  $id — ${COMP_DESC[$id]}? [Y/n]" yn y
                   else
                       ask "  $id — ${COMP_DESC[$id]}? [y/N]" yn n
                   fi
                   [[ "$REPLY" == y ]] && SELECTED[$id]=1
               done ;;
            n) ;;
        esac
    done
}

# resolve_requirements
# Adds components that selected ones depend on (unless already installed).
resolve_requirements() {
    local changed=1 id dep deps
    while (( changed )); do
        changed=0
        for id in "${COMP_IDS[@]}"; do
            [[ -n "${SELECTED[$id]:-}" && -n "${COMP_REQUIRES[$id]}" ]] || continue
            IFS=',' read -r -a deps <<< "${COMP_REQUIRES[$id]}"
            for dep in "${deps[@]}"; do
                [[ -n "${COMP_CAT[$dep]:-}" ]] || die "component '$id' requires unknown '$dep'"
                [[ -n "${SELECTED[$dep]:-}" ]] && continue
                case "${COMP_STATE[$dep]}" in
                    installed) ;;
                    unsupported)
                        warn "dropping $id: it needs $dep, which is unavailable (${COMP_REASON[$dep]})"
                        unset "SELECTED[$id]"
                        changed=1
                        break ;;
                    *)
                        info "adding $dep (required by $id)"
                        SELECTED[$dep]=1
                        changed=1 ;;
                esac
            done
        done
    done
}

# print_selection  — the final plan, grouped by category. Sets PLAN to the
# ordered list of component ids.
print_selection() {
    local cat id line
    PLAN=()
    heading 'Installation plan'
    for cat in "${CAT_IDS[@]}"; do
        line=''
        while IFS= read -r id; do
            [[ -n "${SELECTED[$id]:-}" ]] || continue
            PLAN+=("$id")
            line+="$id "
        done < <(category_components "$cat")
        [[ -n "$line" ]] && printf '  %s%-28s%s %s\n' "$C_BOLD" "${CAT_TITLE[$cat]}" "$C_RESET" "$line"
    done
    if (( ${#PLAN[@]} == 0 )); then
        echo '  (nothing selected)'
    else
        printf '\n  %d component(s) selected.\n' "${#PLAN[@]}"
    fi
}
