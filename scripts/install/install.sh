#!/usr/bin/env bash

shopt -s dotglob nullglob

script_directory="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
modules_directory="$script_directory/modules"
modules=("$modules_directory"/*.sh "$modules_directory"/*/*.sh)

log() {
    local type="${1^^}"
    local message="$2"

    local RED="\033[0;31m"
    local GREEN="\033[0;32m"
    local BLUE="\033[0;34m"
    local RESET="\033[0m"

    local type_color
    case "$type" in
    "ERROR") type_color="$RED" ;;
    "SUCCESS") type_color="$GREEN" ;;
    "INFO") type_color="$BLUE" ;;
    *)
        log error "invalid log type: $type"
        return 1
        ;;
    esac

    local print=(
        printf "%b[%s]%b %s\n"
        "$type_color" "$type" "$RESET"
        "$message"
    )

    if [[ "$type" == "ERROR" ]]; then
        "${print[@]}" >&2
    else
        "${print[@]}"
    fi

    return 0
}

copy_file() {
    local source="$1"
    local destination="$2"

    local destination_directory
    destination_directory="$(dirname "$destination")"

    if [[ ! -f "$source" ]]; then
        log error "the source file is missing: $source"
        return 1
    fi

    local prefix=()
    [[ "$destination" != "$HOME/"* ]] &&
        prefix=(sudo)

    if [[ -f "$destination" ]] && cmp -s "$source" "$destination"; then
        log info "the destination already exists and is identical to the source: $source = $destination"
        return 0
    fi

    if [[ ! -d "$destination_directory" ]]; then
        if ! "${prefix[@]}" mkdir -p "$destination_directory"; then
            log error "failed to create the destination directory: $destination_directory"
            return 1
        fi
        log success "created the destination directory: $destination_directory"
    fi

    if ! "${prefix[@]}" cp -T "$source" "$destination"; then
        log error "failed to copy the source to the destination: $source -> $destination"
        return 1
    fi
    log success "copied the source to the destination: $source -> $destination"

    return 0
}

prompt() {
    local prompt="$1"

    if [[ -z "$prompt" ]]; then
        log error "the prompt is empty"
        return 1
    fi

    local option
    read -rp "$prompt [Y/n] " option || return 1
    [[ -n "$option" && "${option,,}" != "y" ]] &&
        return 1

    return 0
}

if ! grep -Fxq "[multilib]" /etc/pacman.conf; then
    log error "enable the multilib repository before executing the script"
    exit 1
fi

if [[ ! -d "$modules_directory" ]]; then
    log error "the modules directory is missing: $modules_directory"
    exit 1
fi

if (("${#modules[@]}" == 0)); then
    log info "the module list is empty"
    exit 0
fi

sudo -v || exit 1

for i in "${!modules[@]}"; do
    module="${modules[i]}"

    module_name="$(basename "$module")"
    module_name="${module_name#[0-9][0-9]_}"

    next_module_name="$(basename "${modules[i + 1]}")"
    next_module_name="${next_module_name#[0-9][0-9]_}"

    if ! (source "$module"); then
        log error "failed to execute the module: $module_name"
        exit 1
    fi
    log success "executed the module: $module_name"

    if ((i + 1 < "${#modules[@]}")); then
        prompt "Execute the next module ($next_module_name)?" || exit 0
    fi
done

log success "the script has finished executing"

if prompt "A reboot is necessary to apply all changes. Reboot now?"; then
    for ((i = 10; i > 0; i--)); do
        log info "rebooting in $i seconds"
        sleep 1
    done

    sudo reboot
fi

exit 0
