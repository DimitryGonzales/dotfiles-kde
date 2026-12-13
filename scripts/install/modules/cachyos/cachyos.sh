module_directory="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

repository_key="F3B607488DB35A47"
key_server="keyserver.ubuntu.com"

gpg_homedir="/etc/pacman.d/gnupg"

cachyos_keyring_url="https://mirror.cachyos.org/repo/x86_64/cachyos/cachyos-keyring-20240331-1-any.pkg.tar.zst"
cachyos_mirrorlist_url="https://mirror.cachyos.org/repo/x86_64/cachyos/cachyos-mirrorlist-27-1-any.pkg.tar.zst"
required_packages=(
    "$cachyos_keyring_url"
    "$cachyos_mirrorlist_url"
)

pacman_cachyos_name="pacman-cachyos.conf"
pacman_cachyos_source="$module_directory/$pacman_cachyos_name"
pacman_cachyos_destination="/etc/$pacman_cachyos_name"

if sudo pacman-key --list-keys "$repository_key" &>/dev/null; then
    log info "the repository key is already imported: $repository_key"
else
    if ! sudo pacman-key --recv-keys "$repository_key" --keyserver "$key_server" &>/dev/null; then
        log error "failed to import the repository key: $repository_key"
        return 1
    fi
    log success "imported the repository key: $repository_key"
fi

if sudo gpg --homedir "$gpg_homedir" --check-sigs "$repository_key" 2>/dev/null | grep -q 'sig! *L.*Pacman Keyring Master Key'; then
    log info "the repository key is already signed: $repository_key"
else
    if ! sudo pacman-key --lsign-key "$repository_key" &>/dev/null; then
        log error "failed to sign the repository key: $repository_key"
        return 1
    fi
    log success "signed the repository key: $repository_key"
fi

if ! sudo pacman -U --needed "${required_packages[@]}"; then
    log error "failed to install the required packages"
    return 1
fi
log success "installed the required packages"

copy_file "$pacman_cachyos_source" "$pacman_cachyos_destination" ||
    return 1

return 0
