yadm_repository_url="https://github.com/DimitryGonzales/dotfiles-kde.git"

if yadm status &>/dev/null; then
    log info "a yadm repository already exists"
    return 0
fi

if ! yadm clone --quiet "$yadm_repository_url"; then
    log error "failed to clone the yadm repository: $yadm_repository_url"
    return 1
fi
log success "cloned the yadm repository: $yadm_repository_url"

if ! yadm checkout --force --quiet; then
    log error "failed to check out the yadm repository"
    return 1
fi
log success "checked out the yadm repository"

return 0
