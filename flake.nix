{
  description = "Jaco's nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs }:
  let
    configuration = { pkgs, config, ... }: {
      nixpkgs.config.allowUnfree = true;

      environment.systemPackages = with pkgs; [
        # Core utilities
        bash
        coreutils
        direnv
        gh
        git
        gnupg
        jq
        neovim
        ripgrep
        starship
        tmux
        wget
        
        # GUI Applications (commented out - don't work properly via nix-darwin)
        # These packages cause issues when installed via nix-darwin on macOS.
        # Recommendation: Install GUI apps via homebrew or directly from vendors
        # 
        # Example using homebrew:
        #   brew install --cask ghostty obsidian raycast visual-studio-code bruno
        #
        # GUI apps that were problematic:
        # - ghostty
        # - vscode  
        # - obsidian
        # - raycast
        # - inkscape
        # - bruno
        
        # Development tools
        autoconf
        automake
        docker-compose
        gcc
        gradle
        heroku
        pandoc
        pnpm
        pyenv
        rbenv
        redis
        yarn
        
        # Programming languages & runtimes
        nodejs
        python312
        ruby
        
        # Graphics & image processing
        imagemagick
        ghostscript
      ];

      # Auto upgrade nix package
      nix.enable = false;  # Using Determinate Nix instead

      # Shell configuration
      programs.zsh = {
        enable = true;
        enableCompletion = true;
        shellInit = ''
          # History
          HISTFILE=~/.history
          SAVEHIST=1000
          setopt appendhistory
          setopt sharehistory
          setopt incappendhistory
        '';
        interactiveShellInit = ''
          # Direnv
          eval "$(${pkgs.direnv}/bin/direnv hook zsh)"
          
          # Rbenv
          eval "$(${pkgs.rbenv}/bin/rbenv init -)"
          
          # Starship prompt
          eval "$(${pkgs.starship}/bin/starship init zsh)"
          
          # Aliases
          alias ..="cd .."
          alias ...="cd ../.."
          alias ....="cd ../../.."
          alias flushdns="sudo dscacheutil -flushcache;sudo killall -HUP mDNSResponder;"
          alias n="nvim"
          alias vi="nvim"
          alias vim="nvim"
          alias oldvim="vim"
          alias vimdiff="nvim -d"
          alias ta="tmux attach"
          alias p="pnpm"
          alias ai="opencode"
          
          # Key bindings
          bindkey '^R' history-incremental-search-backward
          bindkey "^[^[[C" forward-word
          bindkey "^[^[[D" backward-word
          bindkey "^[[3~" delete-char
          bindkey "^[[H" beginning-of-line
          bindkey "^[[F" end-of-line
          
          # Auto run and attach tmux
          if [ -z "$TMUX" ]; then
            if [[ "$TERM_PROGRAM" != "vscode" ]]; then
              if ${pkgs.tmux}/bin/tmux has-session 2>/dev/null; then
                if [ "$(${pkgs.tmux}/bin/tmux list-clients 2>/dev/null | wc -l)" -gt 0 ]; then
                  :
                else
                  ${pkgs.tmux}/bin/tmux attach
                fi
              else
                ${pkgs.tmux}/bin/tmux
              fi
            fi
          fi
        '';
      };

      programs.bash = {
        enable = true;
        completion.enable = true;
        interactiveShellInit = ''
          eval "$(${pkgs.direnv}/bin/direnv hook bash)"
          
          eval "$(${pkgs.rbenv}/bin/rbenv init -)"
        '';
      };

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      # Note: programs.starship, programs.tmux, and programs.git are not available
      # in nix-darwin. Configure these manually:
      # - starship: already initialized in zsh interactiveShellInit
      # - tmux: create ~/.tmux.conf with your settings
      # - git: create ~/.gitconfig with your settings

      environment.variables = {
        EDITOR = "nvim";
        LANG = "en_US.UTF-8";
        ANDROID_HOME = "$HOME/Library/Android";
        ANDROID_SDK_ROOT = "$HOME/Library/Android";
        JAVA_HOME = "/usr/libexec/java_home -v 11";
      };

      environment.shellInit = ''
        # Android dev
        export PATH=$PATH:$ANDROID_HOME/sdk/emulator
        export PATH=$PATH:$ANDROID_HOME/sdk/tools
        export PATH=$PATH:$ANDROID_HOME/sdk/tools/bin
        export PATH=$PATH:$ANDROID_HOME/sdk/platform-tools
        export PATH=$PATH:$ANDROID_HOME/sdk/cmdline-tools/latest/bin
        
        # Meteor dev
        export PATH=$HOME/.meteor:$PATH
        
        # LM Studio
        export PATH="$PATH:$HOME/.lmstudio/bin"
        
        # Local bin
        export PATH="$PATH:$HOME/.local/bin"
        
        # opencode
        export PATH="$HOME/.opencode/bin:$PATH"
        
        # pnpm
        export PNPM_HOME="$HOME/Library/pnpm"
        case ":$PATH:" in
          *":$PNPM_HOME:"*) ;;
          *) export PATH="$PNPM_HOME:$PATH" ;;
        esac
      '';

      # Set Git commit hash for darwin-version
      system.configurationRevision = self.rev or self.dirtyRev or null;

      # Used for backwards compatibility
      system.stateVersion = 5;

      # Platform-specific settings
      nixpkgs.hostPlatform = "aarch64-darwin";
    };
  in
  {
    darwinConfigurations."Jacos-MacBook-Air-2" = nix-darwin.lib.darwinSystem {
      modules = [
        configuration
      ];
    };

    darwinPackages = self.darwinConfigurations."Jacos-MacBook-Air-2".pkgs;
  };
}
