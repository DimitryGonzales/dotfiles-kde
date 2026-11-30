git_options=(
    user.email:125162224+DimitryGonzales@users.noreply.github.com
    user.name:DimitryGonzales
    credential.helper:store
)

if (("${#git_options[@]}" == 0)); then
    log info "the git option list is empty"
    return 0
fi

for entry in "${git_options[@]}"; do
    option="${entry%%:*}"
    value="${entry#*:}"

    if [[ "$(git config --global --get "$option")" == "$value" ]]; then
        log info "the git option is already set to the value: $option = $value"
        continue
    fi

    if ! git config --global "$option" "$value"; then
        log error "failed to set the git option to the value: $option = $value"
        return 1
    fi
    log success "set the git option to the value: $option = $value"
done

return 0
