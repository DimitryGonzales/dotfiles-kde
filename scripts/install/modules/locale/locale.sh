module_directory="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

locale_gen_name="locale.gen"
locale_gen_source="$module_directory/$locale_gen_name"
locale_gen_destination="/etc/$locale_gen_name"

locale_conf_name="locale.conf"
locale_conf_source="$module_directory/$locale_conf_name"
locale_conf_destination="/etc/$locale_conf_name"

if [[ ! -f "$locale_gen_source" ]]; then
    log error "the locale generation file is missing: $locale_gen_source"
    return 1
fi

copy_file "$locale_gen_source" "$locale_gen_destination" ||
    return 1

if ! sudo locale-gen >/dev/null; then
    log error "failed to generate the locales"
    return 1
fi
log success "generated the locales"

if [[ ! -f "$locale_conf_source" ]]; then
    log error "the locale configuration file is missing: $locale_conf_source"
    return 1
fi

copy_file "$locale_conf_source" "$locale_conf_destination" ||
    return 1

return 0
