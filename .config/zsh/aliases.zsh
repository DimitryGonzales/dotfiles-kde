# Files
alias cat="bat"

alias cp="cp -v"
alias mkdir="mkdir -pv"
alias mv="mv -v"
alias rm="rm -v"

alias ls="eza -lgh --icons --hyperlink --group-directories-first"
alias lsa="ls -a"

# Packages
alias clean="sudo rm -r /var/cache/pacman/pkg/download-*; yes | paru -Sccd"

alias p="paru"
alias pcachy="p --config /etc/pacman-cachyos.conf"

alias updateeac="pcachy -Sy --needed cachyos-eac-signing-key cachyos-keyring cachyos-mirrorlist systemd-boot-cachyos-signed"
alias update="p && updateeac"
