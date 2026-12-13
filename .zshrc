# Enable completion
autoload -Uz compinit
compinit

# Enable history
HISTFILE=~/.histfile

HISTORY_SIZE=1000
HISTSIZE="$HISTORY_SIZE"
SAVEHIST="$HISTORY_SIZE"

# Set keymap
bindkey -e
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Sources
source ~/.config/zsh/aliases.zsh
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source ~/.config/zsh/prompt.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh # (it must be sourced at the end, but before the zsh-history-substring-search plugin)
source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
