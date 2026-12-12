packages=(
    # Browsers
    brave-origin-bin
    helium-browser-bin
    torbrowser-launcher

    # Dev
    docker docker-buildx docker-compose
    git
    jdk-openjdk
    nodejs
    python
    shellcheck shfmt
    zed

    # Fonts
    inter-font
    ttf-jetbrains-mono-nerd
    ttf-liberation
    noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra

    # Gaming
    gamemode lib32-gamemode
    heroic-games-launcher-bin
    mangohud lib32-mangohud
    proton-ge-custom-bin
    steam #millennium-bin

    # KDE
    ark 7zip unarchiver unrar
    dolphin dolphin-plugins ffmpegthumbs kdegraphics-thumbnailers
    dragon
    filelight
    koko
    konsole
    partitionmanager
    plasma-login-manager
    plasma-meta

    # Media
    constrict
    spotify-launcher
    yt-dlp

    # Pacman
    pacman-contrib
    reflector

    # Devices
    opentabletdriver
    piper
    ventoy-bin

    # Security
    ente-auth-bin
    proton-vpn-gtk-app
    ufw
    veracrypt

    # Social
    element-desktop
    fluxer-bin
    session-desktop-bin
    signal-desktop
    vesktop-bin

    # System
    fuse2 fuse3
    mesa lib32-mesa vulkan-radeon lib32-vulkan-radeon
    pipewire lib32-pipewire pipewire-alsa pipewire-audio pipewire-jack lib32-pipewire-jack pipewire-pulse wireplumber

    # Terminal
    bat
    eza
    micro
    yadm
    zsh zsh-autosuggestions zsh-completions zsh-pure-prompt zsh-syntax-highlighting

    # Theme
    bibata-cursor-theme-bin
    darkly-bin darkly-gtk-git
)

if (("${#packages[@]}" == 0)); then
    log info "the package list is empty"
    return 0
fi

if ! paru -S --needed "${packages[@]}"; then
    log error "failed to install the packages"
    return 1
fi
log success "installed the packages"

return 0
