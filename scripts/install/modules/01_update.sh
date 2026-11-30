if ! sudo pacman -Syu; then
    log error "failed to update the system"
    return 1
fi
log success "updated the system"

return 0
