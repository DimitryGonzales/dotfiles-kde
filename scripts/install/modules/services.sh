services=(
    system:docker.socket
    system:paccache.timer
    system:plasmalogin.service
    system:reflector.timer
    system:systemd-oomd.service
    system:systemd-resolved.service
    system:tor.service
    system:ufw.service

    user:opentabletdriver.service
)

if (("${#services[@]}" == 0)); then
    log info "the service list is empty"
    return 0
fi

for entry in "${services[@]}"; do
    type="${entry%%:*}"
    service="${entry#*:}"

    case "$type" in
    "system")
        prefix=(sudo)
        ;;
    "user")
        prefix=()
        ;;
    *)
        log error "invalid service type: $service ($type)"
        return 1
        ;;
    esac

    if "${prefix[@]}" systemctl "--$type" is-enabled --quiet "$service"; then
        log info "the service is already enabled: $service ($type)"
        continue
    fi

    if ! "${command[@]}" systemctl "--$type" enable --quiet "$service"; then
        log error "failed to enable the service: $service ($type)"
        return 1
    fi
    log success "enabled the service: $service ($type)"
done

return 0
