software_directory="$HOME/software"

directories=(
    # Home
    "$HOME/wallpapers"

    # Software
    "$software_directory/apps"
    "$software_directory/games"
    "$software_directory/prefixes"
)

if (("${#directories[@]}" == 0)); then
    log info "the directory list is empty"
    return 0
fi

for directory in "${directories[@]}"; do
    prefix=()
    [[ "$directory" != "$HOME/"* ]] &&
        prefix=(sudo)

    if [[ -d "$directory" ]]; then
        log info "the directory already exists: $directory"
        continue
    fi

    if ! "${prefix[@]}" mkdir -p "$directory"; then
        log error "failed to create the directory: $directory"
        return 1
    fi
    log success "created the directory: $directory"
done

return 0
