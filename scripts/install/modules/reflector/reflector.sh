module_directory="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

reflector_conf_name="reflector.conf"
reflector_conf_source="$module_directory/$reflector_conf_name"
reflector_conf_destination="/etc/xdg/reflector/$reflector_conf_name"

if [[ ! -f "$reflector_conf_source" ]]; then
    log error "the reflector configuration file is missing: $reflector_conf_source"
    return 1
fi

copy_file "$reflector_conf_source" "$reflector_conf_destination" ||
    return 1

return 0
