# Files
alias cat="bat"

alias cp="cp -v"
alias mkdir="mkdir -pv"
alias mv="mv -v"
alias rm="rm -v"

alias ls="eza -lgh --icons --hyperlink --group-directories-first"
alias lsa="ls -a"

# Packages
alias c="sudo rm -rf /var/cache/pacman/pkg/download-*(N); yes | paru -Sccd"

alias p="paru"
alias pcachy="p --config /etc/pacman-cachyos.conf"

cachy_repository_packages=(
    cachyos-keyring
    cachyos-mirrorlist
)
alias ucachyrepo='pcachy -Sy --needed cachyos/${^cachy_repository_packages}'

cachy_eac_packages=(
    cachyos-eac-signing-key
    linux-cachyos-eac
    systemd-boot-cachyos-signed
)
alias ucachyeac='pcachy -Sy --needed cachyos/${^cachy_eac_packages}'

alias u="p -Syu --ignore ${(j:,:)cachy_eac_packages} && ucachyrepo && ucachyeac && c"
