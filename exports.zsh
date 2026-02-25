# ~/.zsh/exports.zsh - Environment variables and PATH

# Reset PATH to system default first
export PATH="/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# Homebrew (Apple Silicon)
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

# rbenv - Ruby version manager
export PATH="$HOME/.rbenv/shims:$HOME/.rbenv/bin:$PATH"

# Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# Warp terminal (if needed)
# export PATH="/Applications/Warp.app/Contents/Resources/bin:$PATH"

# ranger CLI 
#export EDITOR=/usr/bin/nano
export EDITOR="/usr/local/bin/code --wait"
export VISUAL="$EDITOR"
