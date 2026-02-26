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
        git-filter-repo
        git-removed-branches
        gnupg
        jq
        neovim
        rename
        ripgrep
        socat
        starship
        tmux
        tree-sitter
        universal-ctags
        wget
        
        # GUI Applications
        ghostty
        vscode
        obsidian
        raycast
        inkscape
        bruno
        
        # Development tools
        aider-chat
        autoconf
        automake
        docker-compose
        flutter
        gcc
        gradle
        heroku
        libtool
        m4
        maven
        nvm
        oci-cli
        pandoc
        pipx
        pnpm
        porter
        pyenv
        rbenv
        redis
        ruby-build
        yarn
        
        # Programming languages & runtimes
        nodejs
        jdk
        jdk11
        jdk17
        openjdk
        python310
        python311
        python312
        python313
        python314
        ruby
        
        # Databases
        mongodb
        mongodb-tools
        mongosh
        
        # Graphics & image processing
        imagemagick
        graphicsmagick
        ghostscript
        gifsicle
        leptonica
        tesseract
        vips
        
        # Media libraries
        aom
        fftw
        highway
        libjpeg
        libjpeg_turbo
        jpeg-xl
        libheif
        libpng
        libraw
        libtiff
        libvmaf
        libwebp
        mozjpeg
        openjpeg
        webp
        x265
        
        # GUI/Graphics libraries
        adwaita-icon-theme
        at-spi2-core
        cairo
        dbus
        fontconfig
        freetype
        fribidi
        gdk-pixbuf
        gettext
        glib
        glib-networking
        gsettings-desktop-schemas
        gtk3
        harfbuzz
        hicolor-icon-theme
        librsvg
        libsoup
        pango
        
        # Math & scientific computing
        hdf5
        imath
        openblas
        openexr
        python312Packages.numpy
        python312Packages.scipy
        z3
        
        # Compression & archiving
        brotli
        lz4
        lzo
        xz
        zlib
        zstd
        
        # Networking & security
        c-ares
        cacert
        gnutls
        gpgme
        libnghttp2
        libnghttp3
        libngtcp2
        libpsl
        nettle
        npth
        nspr
        nss
        openssl
        openssl_1_1
        p11-kit
        pinentry
        unbound
        wireguard-tools
        
        # XML/Text processing
        graphite2
        icu
        jansson
        libxml2
        libyaml
        oniguruma
        pcre2
        simdjson
        utf8proc
        uthash
        
        # Misc libraries
        bfg-repo-cleaner
        bundletool
        cocoapods
        gdbm
        gmp
        hwloc
        isl
        jasper
        jbig2dec
        libaec
        libarchive
        libassuan
        libb2
        libdatrie
        libde265
        libdeflate
        libdicom
        libepoxy
        libevent
        libexif
        libgcrypt
        libgpg-error
        libgsf
        libidn
        libidn2
        libimagequant
        libksba
        liblqr1
        libmatio
        libmpc
        libofx
        libomp
        libraqm
        libspng
        libtasn1
        libthai
        libunistring
        libusb1
        libuv
        lcms2
        llvm
        lpeg
        luajit
        luv
        mpfr
        ncurses
        openslide
        opensp
        openmpi
        pixman
        pkg-config
        pmix
        poppler
        python312Packages.packaging
        python312Packages.pillow
        python312Packages.pycparser
        readline
        shared-mime-info
        sqlite
        unibilium
        wimlib
        xorg.libX11
        xorg.libXau
        xorg.libxcb
        xorg.libXdmcp
        xorg.libXext
        xorg.libXfixes
        xorg.libXi
        xorg.libXrender
        xorg.libXtst
        xorg.xorgproto
        xsimd
      ];

      # Auto upgrade nix package and the daemon service
      services.nix-daemon.enable = true;
      nix.package = pkgs.nix;

      # Enable flakes
      nix.settings.experimental-features = "nix-command flakes";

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
        shellAliases = {
          ".." = "cd ..";
          "..." = "cd ../..";
          "...." = "cd ../../..";
          "flushdns" = "sudo dscacheutil -flushcache;sudo killall -HUP mDNSResponder;";
          "n" = "nvim";
          "vi" = "nvim";
          "vim" = "nvim";
          "oldvim" = "vim";
          "vimdiff" = "nvim -d";
          "ta" = "tmux attach";
          "p" = "pnpm";
          "ai" = "opencode";
        };
      };

      programs.bash = {
        enable = true;
        enableCompletion = true;
        interactiveShellInit = ''
          eval "$(${pkgs.direnv}/bin/direnv hook bash)"
          
          eval "$(${pkgs.rbenv}/bin/rbenv init -)"
        '';
      };

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      programs.starship = {
        enable = true;
        config = {
          buf.format = "(with [$symbol$version ]($style))";
          bun.format = "(via [$symbol($version )]($style))";
          c.format = "(via [$symbol($version(-$name) )]($style))";
          cmake.format = "(via [$symbol($version )]($style))";
          cobol.format = "(via [$symbol($version )]($style))";
          crystal.format = "(via [$symbol($version )]($style))";
          daml.format = "(via [$symbol($version )]($style))";
          dart.format = "(via [$symbol($version )]($style))";
          deno.format = "(via [$symbol($version )]($style))";
          dotnet.format = "(via [$symbol($version )(🎯 $tfm )]($style))";
          elixir.format = "(via [$symbol($version \\(OTP $otp_version\\) )]($style))";
          elm.format = "(via [$symbol($version )]($style))";
          erlang.format = "(via [$symbol($version )]($style))";
          fennel.format = "(via [$symbol($version )]($style))";
          golang.format = "(via [$symbol($version )]($style))";
          haskell.format = "(via [$symbol($version )]($style))";
          helm.format = "(via [$symbol($version )]($style))";
          java.format = "(via [$symbol($version )]($style))";
          julia.format = "(via [$symbol($version )]($style))";
          kotlin.format = "(via [$symbol($version )]($style))";
          lua.format = "(via [$symbol($version )]($style))";
          nim.format = "(via [$symbol($version )]($style))";
          nodejs.format = "(via [$symbol($version )]($style))";
          ocaml.format = "(via [$symbol($version )(\\($switch_indicator$switch_name\\) )]($style))";
          opa.format = "(via [$symbo($version ]($style))";
          package.format = "(is [$symbol$version]($style) )";
          perl.format = "(via [$symbol($version )]($style))";
          php.format = "(via [$symbol($version )]($style))";
          purescript.format = "(via [$symbol($version )]($style))";
          python.format = "(via [\${symbol}\${pyenv_prefix}($version )(\\($virtualenv\\) )]($style))";
          raku.format = "(via [$symbol($version-$vm_version )]($style))";
          red.format = "(via [$symbol($version )]($style))";
          rlang.format = "(via [$symbol($version )]($style))";
          ruby.format = "(via [$symbol($version )]($style))";
          rust.format = "(via [$symbol($version )]($style))";
          scala.format = "(via [$symbol($version )]($style))";
          swift.format = "(via [$symbol($version )]($style))";
          typst.format = "(via [$symbol($version )]($style))";
          vagrant.format = "(via [$symbol($version )]($style))";
          vlang.format = "(via [$symbol($version )]($style))";
          zig.format = "(via [$symbol($version )]($style))";
        };
      };

      programs.tmux = {
        enable = true;
        extraConfig = ''
          set -g default-terminal "screen-256color"
          set -ga terminal-overrides ",*256col*:Tc"
        '';
      };

      programs.git = {
        enable = true;
        config = {
          user = {
            name = "Jaco Swarts";
            email = "jaco@vatfree.com";
          };
          core = {
            editor = "nvim";
            excludesFile = "~/.gitignore_global";
          };
          alias = {
            co = "checkout";
            up = "push -u origin HEAD";
            graph = "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(bold yellow)%d%C(reset)' --all";
            rmb = "removed-branches --prune";
          };
          status = {
            submoduleSummary = true;
          };
          diff = {
            submodule = "log";
          };
          pull = {
            rebase = false;
          };
        };
      };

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
