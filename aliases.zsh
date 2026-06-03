# ~/.zsh/aliases.zsh - Aliases configuration
# Navigation
alias ll="eza --icons --grid --git"
alias cdd='z'
alias treeview='ranger'

# Infisical Secrets Management
# Use this alias to run commands with the correct secrets.
# example: `tpl-secrets bash demo.sh`

# https://eu.infisical.com/organizations/ba336f37-ecb0-43aa-85c7-b0c13476dc82/projects/secret-management/8c1f5102-a762-492b-9108-5497391bac2c/overview
tpl-secrets() {
  infisical run --projectId 8c1f5102-a762-492b-9108-5497391bac2c --silent -- "$@"
}
