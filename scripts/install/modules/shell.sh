shell_name="zsh"

if ! shell_path="$(command -v "$shell_name")"; then
    log error "failed to determine the shell path: $shell_name"
    return 1
fi

if [[ "$SHELL" == "$shell_path" ]]; then
    log info "the shell is already the default: $shell_path"
    return 0
fi

if ! chsh -s "$shell_path" >/dev/null; then
    log error "failed to set the shell as the default: $shell_path"
    return 1
fi
log success "set the shell as the default: $shell_path"

return 0
