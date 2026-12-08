module_directory="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

mount_options_name="mount_options.conf"
mount_options_source="$module_directory/$mount_options_name"
mount_options_destination="/etc/udisks2/$mount_options_name"

if [[ ! -f "$mount_options_source" ]]; then
    log error "the mount options file is missing: $mount_options_source"
    return 1
fi

copy_file "$mount_options_source" "$mount_options_destination" ||
    return 1

return 0
