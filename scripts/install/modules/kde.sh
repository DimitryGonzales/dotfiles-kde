config_directory="$HOME/.config"

kdeglobals_path="$config_directory/kdeglobals"
plasma_localerc_path="$config_directory/plasma-localerc"

kfiledialog_keys=(
    # Places icons
    "Places Icons Auto-resize:false"
    "Places Icons Static Size:22"

    # View icon sizes
    "detailViewIconSize:32"
    "iconViewIconSize:64"
    "listViewIconSize:32"
)

locale_keys=(
    "LANG:en_US.UTF-8"
    "LC_ADDRESS:pt_BR.UTF-8"
    "LC_MEASUREMENT:pt_BR.UTF-8"
    "LC_MONETARY:pt_BR.UTF-8"
    "LC_NAME:pt_BR.UTF-8"
    "LC_NUMERIC:pt_BR.UTF-8"
    "LC_PAPER:pt_BR.UTF-8"
    "LC_TELEPHONE:pt_BR.UTF-8"
    "LC_TIME:pt_BR.UTF-8"
)

set_kde_keys() {
    local file="$1"
    local group="$2"
    shift 2

    local file_name entry key value

    if [[ ! -f "$file" ]]; then
        log error "the file does not exist: $file"
        return 1
    fi

    if (("${#@}" == 0)); then
        log info "the kde key list is empty"
        return 0
    fi

    file_name="$(basename "$file")"

    for entry in "$@"; do
        key="${entry%%:*}"
        value="${entry#*:}"

        if [[ "$(kreadconfig6 --file "$file" --group "$group" --key "$key")" == "$value" ]]; then
            log info "the kde key is already set to the value: $key ($file_name > $group) = $value"
            continue
        fi

        if ! kwriteconfig6 --file "$file" --group "$group" --key "$key" "$value"; then
            log error "failed to set the kde key to the value: $key ($file_name > $group) = $value"
            return 1
        fi
        log success "set the kde key to the value: $key ($file_name > $group) = $value"
    done

    return 0
}

set_kde_keys "$kdeglobals_path" "KFileDialog Settings" "${kfiledialog_keys[@]}" ||
    return 1
set_kde_keys "$plasma_localerc_path" "Formats" "${locale_keys[@]}" ||
    return 1

return 0
