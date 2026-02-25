# ~/.zshrc - Main zsh configuration file
# Modular configuration loaded from ~/.zsh/

# Directory containing modular zsh configs
ZSH_CONFIG_DIR="${HOME}/.zsh"

# Ensure directory exists
[[ ! -d "$ZSH_CONFIG_DIR" ]] && mkdir -p "$ZSH_CONFIG_DIR"

# Load all modular configuration files in order
# Files are sourced in alphabetical order, so use numeric prefixes if order matters
for config_file in "${ZSH_CONFIG_DIR}"/*.zsh(N); do
  [[ -f "$config_file" ]] && source "$config_file"
done

# Source local machine-specific config (not versioned)
[[ -f "${ZSH_CONFIG_DIR}/local.zsh" ]] && source "${ZSH_CONFIG_DIR}/local.zsh"

# To add a new module:
# 1. Create a file in ~/.zsh/ (e.g., ~/.zsh/myconfig.zsh)
# 2. Reload: source ~/.zshrc
#
# To disable a module temporarily:
# Rename it with a different extension (e.g., myconfig.zsh.disabled)
