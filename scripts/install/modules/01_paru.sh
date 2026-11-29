paru_package="paru-bin"

# Check if paru is already installed
if command -v paru >/dev/null; then
    log info "paru is already installed"
    return 0
fi

# Install paru
if ! (
    sudo pacman -S --needed base-devel git &&
        cd /tmp &&
        git clone --quiet "https://aur.archlinux.org/$paru_package.git" &&
        cd "$paru_package" &&
        makepkg -si
); then
    log error "failed to install paru"
    return 1
fi

log success "installed paru"

return 0
