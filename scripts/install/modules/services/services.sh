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

        copy_file "$module_directory/$custom_service" "$custom_service_destination" || return 1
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

for entry in "${custom_services[@]}" "${package_services[@]}"; do
    type="${entry%%:*}"
    service="${entry#*:}"

    case "$type" in
    "system") prefix=(sudo) ;;
    "user") prefix=() ;;
    *)
        log error "invalid service type: $service ($type)"
        return 1
        ;;
    esac

    if "${prefix[@]}" systemctl "--$type" is-enabled --quiet "$service"; then
        log info "the service is already enabled: $service ($type)"
        continue
    fi

    if ! "${prefix[@]}" systemctl "--$type" enable --quiet "$service"; then
        log error "failed to enable the service: $service ($type)"
        return 1
    fi
    log success "enabled the service: $service ($type)"
done

return 0
