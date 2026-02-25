# Zsh Configuration

Modular Zsh configuration for macOS with Homebrew.

## Overview

This directory contains a modular zsh configuration system. The main `~/.zshrc` file loads all `*.zsh` files from this directory in alphabetical order.

## File Structure

```
~/.zsh/
├── README.md           # This file
├── aliases.zsh         # Command aliases
├── completions.zsh     # Tab completion settings
├── exports.zsh         # Environment variables and PATH
├── local.zsh           # Machine-specific settings (not versioned)
├── tools.zsh           # Tool initializations (zoxide, mise, etc.)
└── ...                 # Add your own modules
```

## Module Descriptions

### `aliases.zsh`
Custom command shortcuts:
- `ll` - List files with icons and git status
- `cdd` - Jump to directories using zoxide

### `completions.zsh`
Zsh tab completion configuration with case-insensitive matching and color support.

### `exports.zsh`
Environment variable definitions and PATH configuration.
Order matters: system paths first, then Homebrew, then rbenv, then custom tools.

### `tools.zsh`
Initializations for external tools:
- [zoxide](https://github.com/ajeetdsouza/zoxide) - Smart cd command
- [mise](https://mise.jdx.dev/) - Universal version manager

### `local.zsh`
Machine-specific configuration that should not be versioned.
Use this for API keys, work-specific aliases, or temporary settings.
This file is ignored by git.

## Usage

### Adding a New Module

1. Create a file in `~/.zsh/` with `.zsh` extension:
   ```bash
   touch ~/.zsh/myconfig.zsh
   ```

2. Add your configuration to the file

3. Reload zsh:
   ```bash
   source ~/.zshrc
   ```

### Temporarily Disabling a Module

Rename the file to change its extension:
```bash
mv ~/.zsh/some-config.zsh ~/.zsh/some-config.zsh.disabled
```

Re-enable by renaming back:
```bash
mv ~/.zsh/some-config.zsh.disabled ~/.zsh/some-config.zsh
```

### Controlling Load Order

Files are loaded in alphabetical order. Use numeric prefixes to control order:
- `10-exports.zsh` (loads first)
- `20-tools.zsh` (loads second)
- `99-local.zsh` (loads last)

## Backup and Version Control

### Initialize Git Repository

```bash
cd ~/.zsh
git init
git add .
git commit -m "Initial zsh configuration"
```

### Push to Remote (GitHub/GitLab)

```bash
git remote add origin https://github.com/YOUR_USERNAME/zsh-config.git
git push -u origin main
```

### Restore on a New Machine

1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/zsh-config.git ~/.zsh
   ```

2. Copy the main `.zshrc` file to your home directory:
   ```bash
   # Option A: Backup existing .zshrc first (recommended)
   [[ -f ~/.zshrc ]] && cp ~/.zshrc ~/.zshrc.backup.$(date +%Y%m%d)
   cp ~/.zsh/.zshrc ~/

   # Option B: Force replace without backup
   cp ~/.zsh/.zshrc ~/
   ```

3. Reload your shell or open a new terminal:
   ```bash
   source ~/.zshrc
   ```

## Troubleshooting

### Changes Not Taking Effect

Reload the configuration:
```bash
source ~/.zshrc
```

Or open a new terminal window.

### Module Not Loading

Check file extension and permissions:
```bash
ls -la ~/.zsh/
```

Ensure the file ends with `.zsh` and is readable.

### Debugging Load Order

Add temporary logging to your modules:
```zsh
echo "Loading: $(basename $0)"
```

## Dependencies

- [zoxide](https://github.com/ajeetdsouza/zoxide) - `brew install zoxide`
- [eza](https://github.com/eza-community/eza) - `brew install eza` (optional, for `ll` alias)

## License

Personal configuration - modify as needed.
