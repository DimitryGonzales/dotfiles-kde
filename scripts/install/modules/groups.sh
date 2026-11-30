groups=(
    docker
    gamemode
    games
)

if (("${#groups[@]}" == 0)); then
    log info "the group list is empty"
    return 0
fi

for group in "${groups[@]}"; do
    if groups "$USER" | grep -Fwq "$group"; then
        log info "the user is already in the group: $USER -> $group"
        continue
    fi

    if ! getent group "$group" >/dev/null; then
        if ! sudo groupadd "$group"; then
            log error "failed to create the group: $group"
            return 1
        fi
        log success "created the group: $group"
    fi

    if ! sudo gpasswd -a "$USER" "$group" >/dev/null; then
        log error "failed to add the user to the group: $USER -> $group"
        return 1
    fi
    log success "added the user to the group: $USER -> $group"
done

return 0
