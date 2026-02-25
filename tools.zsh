# ~/.zsh/tools.zsh - Development tools initialization

# zoxide - smart cd command
# https://github.com/ajeetdsouza/zoxide
eval "$(zoxide init zsh)"

# mise - universal version manager (formerly rtx)
# https://mise.jdx.dev/
eval "$(/opt/homebrew/bin/mise activate zsh)"
