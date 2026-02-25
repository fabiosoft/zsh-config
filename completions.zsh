# ~/.zsh/completions.zsh - Completion configuration

# Enable zsh completions
autoload -Uz compinit
compinit -d "$HOME/.zcompdump"

# Completion styles
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
