#!/usr/bin/env bash

# Shell options
shopt -s dotglob nullglob

# Variables
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RESET='\033[0m'

script_dir="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
modules_dir="$script_dir/modules"

modules=("$modules_dir"/*.sh "$modules_dir"/*/*.sh)

# Functions
log() {
    local type="${1^^}"
    local message="$2"

    # Define the type color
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

    # Print the message
    local command=(
        printf "%b[%s]%b %s\n"
        "$type_color" "$type" "$RESET"
        "$message"
    )

    if [[ "$type" == "ERROR" ]]; then
        "${command[@]}" >&2
    else
        "${command[@]}"
    fi

    return 0
}

prompt() {
    local prompt="$1"

    # Check if the prompt is empty
    if [[ -z "$prompt" ]]; then
        log error "the prompt can't be empty"
        return 1
    fi

    # Get the option
    local option
    read -rp "$prompt [Y/n] " option || return 1

    [[ -n "$option" && "${option,,}" != "y" ]] &&
        return 1

    return 0
}

copy_file() {
    local source="$1"
    local destination="$2"

    local destination_directory
    destination_directory="$(dirname "$destination")"

    # Check if the source file exists
    if [[ ! -f "$source" ]]; then
        log error "the source file doesn't exist: $source"
        return 1
    fi

    # Use elevated privileges for destinations outside the home directory
    local prefix=()

    [[ "$destination" != "$HOME/"* ]] &&
        prefix=(sudo)

    # Check whether the destination already exists and if is identical to the source
    if [[ -f "$destination" ]] && cmp -s "$source" "$destination"; then
        log info "the destination already exists and is identical to the source: $source = $destination"
        return 0
    fi

    # Create the destination directory if it doesn't exist
    if [[ ! -d "$destination_directory" ]]; then
        if ! "${prefix[@]}" mkdir -p "$destination_directory"; then
            log error "failed to create the destination directory: $destination_directory"
            return 1
        fi

        log success "created the destination directory: $destination_directory"
    fi

    # Copy the source to the destination
    if ! "${prefix[@]}" cp -T "$source" "$destination"; then
        log error "failed to copy the source to the destination: $source -> $destination"
        return 1
    fi

    log success "copied the source to the destination: $source -> $destination"

    return 0
}

# Check if the modules directory exists
if [[ ! -d "$modules_dir" ]]; then
    log error "the modules directory doesn't exist: $modules_dir"
    exit 1
fi

# Check if the multilib repository is enabled
if ! grep -Fxq "[multilib]" /etc/pacman.conf; then
    log error "enable the multilib repository before executing the script"
    exit 1
fi

# Elevate privileges
sudo -v || exit 1

# Update the system
if ! sudo pacman -Syu; then
    log error "failed to update the system"
    exit 1
fi

log success "updated the system"

# Check if the module list is empty
if (("${#modules[@]}" == 0)); then
    log info "there are no modules to execute"
else
    # Execute the modules
    for i in "${!modules[@]}"; do
        module="${modules[i]}"

        module_name="$(basename "$module")"
        module_name="${module_name#[0-9][0-9]_}"

        if ((i > 0)); then
            prompt "Execute the next module ($module_name)?" || exit 0
        fi

        clear

        if ! source "$module"; then
            log error "failed to execute the module: $module_name"
            exit 1
        fi

        log success "executed the module: $module_name"
    done
fi

# Finish/Reboot
log success "the script has finished executing"

if prompt "A reboot is necessary to apply all changes. Reboot now?"; then
    for ((i = 10; i > 0; i--)); do
        log info "rebooting in $i seconds"
        sleep 1
    done

    sudo reboot
fi
