packages=(
    # Browsers
    brave-origin-bin
    helium-browser-bin
    torbrowser-launcher

    # Dev
    git less libsecret
    jdk-openjdk
    nodejs npm
    python python-pip
    zed

    # Dev: docker
    docker docker-buildx
    docker-compose

    # Dev: shell
    shellcheck
    shfmt

    # Devices
    opentabletdriver
    piper
    ventoy-bin

    # Filesystems
    e2fsprogs
    fuse2 fuse3

    # Fonts
    inter-font
    ttf-jetbrains-mono-nerd
    ttf-liberation
    noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra

    # Gaming
    heroic-games-launcher-bin
    proton-ge-custom-bin
    steam ntsync-autoload #millennium-bin

    # Gaming: gamemode
    lib32-gamemode
    gamemode

    # Gaming: mangohud
    lib32-mangohud
    mangohud

    # KDE
    ark 7zip unarchiver unrar
    dolphin dolphin-plugins ffmpegthumbs kdegraphics-thumbnailers
    filelight
    koko
    kwallet kwalletmanager
    partitionmanager
    plasma-login-manager
    plasma-meta

    # Media
    constrict libva-utils
    spotify-launcher
    vlc vlc-plugins-all
    yt-dlp

    # Security
    ente-auth-bin
    proton-vpn-gtk-app
    ufw
    veracrypt

    # Social
    element-desktop
    fluxer-bin
    session-desktop-bin libappindicator
    signal-desktop
    vesktop-bin

    # System
    reflector
    yadm

    # System: amdgpu
    lib32-mesa
    lib32-vulkan-icd-loader
    lib32-vulkan-radeon
    mesa
    vulkan-icd-loader
    vulkan-radeon

    # System: pipewire
    lib32-pipewire lib32-pipewire-jack
    pipewire pipewire-alsa pipewire-audio pipewire-jack pipewire-pulse
    wireplumber

    # Terminal
    bat
    eza
    ghostty
    micro wl-clipboard

    # Terminal: zsh
    zsh zsh-autosuggestions zsh-completions zsh-history-substring-search zsh-syntax-highlighting
    zsh-pure-prompt

    # Theme
    bibata-cursor-theme-bin
    darkly-bin darkly-gtk-git
    libadwaita-without-adwaita

    # Wine
    wine
    wine-gecko
    wine-mono

    # Multi-package dependencies
    kdialog   # helium-browser-bin proton-ge-custom-bin
    libnotify # brave-origin-bin vesktop-bin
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
