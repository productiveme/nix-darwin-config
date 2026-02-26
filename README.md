# Nix-Darwin Configuration

This flake configuration replaces all your Homebrew packages with Nix and configures your shell environment declaratively using Nix flakes.

## Prerequisites

Before using this configuration, you need to install Nix with flakes support. We recommend using the **Determinate Nix Installer** (from Determinate Systems) which provides the smoothest experience and includes flakes support by default.

### Installing Nix

**Recommended: Determinate Nix Installer**

Install Nix with a single command:

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

This installer:
- Enables Nix flakes by default
- Provides a clean uninstaller (`/nix/nix-installer uninstall`)
- Works on macOS (Apple Silicon & Intel), Linux, and WSL
- Includes the nix-daemon for multi-user installations

**Alternative: Official Nix Installer**

If you prefer the official installer:

```bash
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
```

Then enable flakes by adding to `~/.config/nix/nix.conf` (create if needed):

```
experimental-features = nix-command flakes
```

**Verify Installation**

After installing, open a new terminal and verify:

```bash
nix --version
```

You should see Nix version information (2.19.0 or higher recommended for best flakes support).

## What's Configured

### Shell & Environment
- **Zsh & Bash**: Configured with history, key bindings, and aliases from your dotfiles
- **Starship**: Prompt configuration matching your `starship.toml`
- **Direnv**: Automatic environment loading with nix-direnv support
- **Tmux**: Auto-attach on shell start (except in VSCode)
- **Git**: Configuration including aliases (co, up, graph, rmb)

### Development Tools
All your tools are now managed by Nix:
- **Core**: neovim, tmux, starship, direnv, ripgrep, gh, jq, git-removed-branches
- **Development**: aider, gradle, maven, docker-compose, flutter
- **Languages**: nodejs, python (3.10-3.14), ruby, java (8, 11, 17, 21)
- **Version managers**: nvm, pyenv, rbenv
- **Databases**: mongodb, redis

### GUI Applications
Managed by Nix:
- **Terminal & Editors**: Ghostty, VSCode
- **Productivity**: Obsidian, Raycast
- **API Tools**: Bruno
- **Design**: Inkscape

## Installation

1. **Move flake to nix-darwin directory**:
```bash
mkdir -p ~/.config/nix-darwin
mv ~/flake.nix ~/.config/nix-darwin/
```

2. **First-time setup**:
```bash
cd ~/.config/nix-darwin
nix run nix-darwin -- switch --flake .
```

3. **Future updates**:
```bash
darwin-rebuild switch --flake ~/.config/nix-darwin
```

## Configuration Details

### Hostname
The configuration uses `"Jacos-MacBook-Air-2"` as the hostname. If your hostname is different, update the `darwinConfigurations` line in `flake.nix`:
```nix
darwinConfigurations."YOUR-HOSTNAME" = nix-darwin.lib.darwinSystem {
```

### Architecture
Currently set to `aarch64-darwin` (Apple Silicon). If you're on Intel Mac, change to:
```nix
nixpkgs.hostPlatform = "x86_64-darwin";
```

### Shell Integration

Your shell aliases from `.alias` are now in `programs.zsh.shellAliases`:
- `..`, `...`, `....` - directory navigation
- `n`, `vi`, `vim` - all point to neovim
- `ta` - tmux attach
- `p` - pnpm shortcut
- `ai` - opencode shortcut
- `flushdns` - DNS cache flushing

### Environment Variables

The following are configured:
- `EDITOR=nvim`
- `LANG=en_US.UTF-8`
- `ANDROID_HOME=$HOME/Library/Android`
- `JAVA_HOME` (via `/usr/libexec/java_home`)
- PATH additions for: meteor, LM Studio, opencode, pnpm, local bin

### What's Not Included

Some things from your dotfiles that still need manual setup:
- **NVM/Node**: Still sourced from `~/.nvm` (or use Nix's nodejs)
- **SDKMAN**: Install manually with `curl -s "https://get.sdkman.io" | bash`
- **Rust/Cargo**: Install with `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`
- **Private configs**: Your `~/.private` file should be created separately

## Updating Packages

```bash
# Update flake inputs (nixpkgs, nix-darwin)
cd ~/.config/nix-darwin
nix flake update

# Apply changes
darwin-rebuild switch --flake ~/.config/nix-darwin
```

## Adding New Packages

Edit `~/.config/nix-darwin/flake.nix`:

**Add to `environment.systemPackages`:**
```nix
environment.systemPackages = with pkgs; [
  # ... existing packages
  your-new-package
];
```

**Apply changes:**
```bash
darwin-rebuild switch --flake ~/.config/nix-darwin
```

## Rollback

If something breaks:
```bash
darwin-rebuild --rollback
```

## Tips

- Use `nix search nixpkgs <package>` to find Nix package names
- All packages are now reproducible and declaratively managed
- Your dotfiles symlinks still work - nix-darwin doesn't manage them
- You can now completely remove Homebrew if desired

## Removing Homebrew (Optional)

Since everything is now managed by Nix, you can optionally remove Homebrew:
```bash
# Uninstall Homebrew (backup first!)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/uninstall.sh)"
```

## Troubleshooting

### Shell doesn't load properly
Make sure nix-darwin is properly initialized:
```bash
cat /etc/zshrc  # Should source nix-darwin
```

### Package not found
Search for the correct package name:
```bash
nix search nixpkgs <package-name>
```

### Git config not applied
The git configuration is declarative. To see what's active:
```bash
git config --list --show-origin
```

### GUI app won't launch
Some GUI apps may need to be in `/Applications`. Nix-darwin should handle this automatically, but if not:
```bash
darwin-rebuild switch --flake ~/.config/nix-darwin
```
