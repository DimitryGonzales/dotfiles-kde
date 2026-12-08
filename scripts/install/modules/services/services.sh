module_directory="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

system_services_dir="/etc/systemd/system"
user_services_dir="$HOME/.config/systemd/user"

custom_services=(
    user:proton-vpn.service
)

package_services=(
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

optional_services=(
    system:fstrim.timer
)

enable_service() {
    local type="$1"
    local service="$2"

    case "$type" in
    "system") prefix=(sudo) ;;
    "user") prefix=() ;;
    *)
        log error "invalid service type: $type ($service)"
        return 1
        ;;
    esac

    if ! "${prefix[@]}" systemctl --"$type" list-unit-files | grep -Fwq "$service"; then
        log error "the service does not exist: $service"
        return 1
    fi

    if "${prefix[@]}" systemctl "--$type" is-enabled --quiet "$service"; then
        log info "the service is already enabled: $service ($type)"
        return 0
    fi

    if ! "${prefix[@]}" systemctl "--$type" enable --quiet "$service"; then
        log error "failed to enable the service: $service ($type)"
        return 1
    fi
    log success "enabled the service: $service ($type)"

    return 0
}

if (("${#custom_services[@]}" == 0)); then
    log info "the custom service list is empty"
else
    for entry in "${custom_services[@]}"; do
        type="${entry%%:*}"
        custom_service="${entry#*:}"

        case "$type" in
        "system") custom_service_destination="$system_services_dir/$custom_service" ;;
        "user") custom_service_destination="$user_services_dir/$custom_service" ;;
        *)
            log error "invalid custom service type: $custom_service ($type)"
            return 1
            ;;
        esac

        copy_file "$module_directory/$custom_service" "$custom_service_destination" ||
            return 1
    done

    if ! sudo systemctl --system daemon-reload; then
        log error "failed to reload the system service manager"
        return 1
    fi
    log success "reloaded the system service manager"

    if ! systemctl --user daemon-reload; then
        log error "failed to reload the user service manager"
        return 1
    fi
    log success "reloaded the user service manager"
fi

(("${#package_services[@]}" == 0)) &&
    log info "the package service list is empty"

if (("${#custom_services[@]}" + "${#package_services[@]}" != 0)); then
    for entry in "${custom_services[@]}" "${package_services[@]}"; do
        type="${entry%%:*}"
        service="${entry#*:}"

        enable_service "$type" "$service" ||
            return 1
    done
fi

if (("${#optional_services[@]}" == 0)); then
    log info "the optional service list is empty"
else
    for entry in "${optional_services[@]}"; do
        type="${entry%%:*}"
        service="${entry#*:}"

        if ! confirm "Enable the optional service: $service ($type)?"; then
            log alert "the optional service was not enabled: $service ($type)"
            continue
        fi

        enable_service "$type" "$service" ||
            return 1
    done
fi

return 0
