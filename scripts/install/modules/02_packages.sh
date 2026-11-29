packages=(
    # Browsers
    brave-origin-bin
    mullvad-browser-bin
    torbrowser-launcher

    # Dev
    docker docker-buildx docker-compose
    git
    insomnia-bin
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
    lutris
    mangohud lib32-mangohud
    proton-ge-custom-bin
    steam #millennium-bin

    # KDE
    ark 7zip unarchiver unrar
    dolphin dolphin-plugins ffmpegthumbs kdegraphics-thumbnailers
    dragon
    filelight
    kcolorchooser
    kdeconnect
    koko
    konsole
    partitionmanager
    plasma-login-manager
    plasma-meta bibata-cursor-theme-bin darkly-bin darkly-gtk-git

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
    telegram-desktop
    vesktop-bin

    # System
    btrfs-progs
    fuse2 fuse3
    mesa lib32-mesa vulkan-radeon lib32-vulkan-radeon
    opentabletdriver
    pacman-contrib
    pipewire lib32-pipewire pipewire-alsa pipewire-audio pipewire-jack lib32-pipewire-jack pipewire-pulse wireplumber
    reflector

    # Terminal
    bat
    eza
    micro
    zsh zsh-autosuggestions zsh-completions zsh-pure-prompt zsh-syntax-highlighting

    # Tools
    constrict
    gallery-dl
    gpu-screen-recorder gpu-screen-recorder-gtk
    piper
    spotify-launcher
    yadm
    yt-dlp
)

# Check if the package list is empty
if [[ "${#packages[@]}" -eq 0 ]]; then
    log info "the package list is empty"
    return 0
fi

# Install the packages
if ! paru -S --needed "${packages[@]}"; then
    log error "failed to install the packages"
    return 1
fi

log success "installed the packages"

return 0
