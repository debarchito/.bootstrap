{ inputs, lib, ... }:
let
  niri-unstable-override = (
    final: prev: {
      niri-unstable = prev.niri-unstable.overrideAttrs (old: {
        cargoDeps = prev.rustPlatform.fetchCargoVendor {
          inherit (old)
            pname
            version
            src
            ;
          hash = "sha256-Aq3Q96cqmJN1Ep/Eno9JydcSwOi6eXJRP21xZ19Qf4I=";
        };
      });
    }
  );
in
{
  flake-file.inputs = {
    niri-source = {
      url = lib.mkDefault "github:barrulus/biri";
      flake = false;
    };
    niri = {
      url = lib.mkDefault "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
      inputs.niri-unstable.follows = lib.mkDefault "niri-source";
    };
  };

  flake.modules.nixos.options-desktop =
    { config, pkgs, ... }:
    {
      imports = [
        inputs.niri.nixosModules.niri
      ];

      config = lib.mkIf config.desktop.niri.enable {
        nixpkgs.overlays = [
          inputs.niri.overlays.niri
          niri-unstable-override
        ];

        programs = {
          niri = {
            enable = true;
            package = pkgs.niri-unstable;
          };
          seahorse.enable = true;
        };

        services = {
          gvfs = {
            enable = true;
            package = pkgs.gnome.gvfs;
          };
          gnome.gnome-keyring.enable = true;
        };

        security.pam.services.login.enableGnomeKeyring = true;

        environment.systemPackages = builtins.attrValues {
          inherit (pkgs)
            xwayland-satellite
            ;
        };
      };
    };

  flake.modules.homeManager.options-desktop =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.niri.homeModules.config
      ];

      config = lib.mkIf config.desktop.niri.enable {
        nixpkgs.overlays = [
          inputs.niri.overlays.niri
          niri-unstable-override
        ];

        programs.niri = {
          package = pkgs.niri-unstable;
          # NOTE: Inlining is fine since the dux-modular-shell is the only niri config i've rn
          config = builtins.readFile ./dux-modular-shell/niri/config.kdl;
        };

        xdg.configFile =
          let
            vars.USERNAME = config.home.username;
          in
          {
            "matugen/templates".source = ./dux-modular-shell/matugen/templates;
            "matugen/config.toml".source = ./dux-modular-shell/matugen/config.toml;
            "matugen/pre-processed-templates/qt5ct/qt5ct.conf".source =
              pkgs.replaceVars ./dux-modular-shell/matugen/templates/pre-processed/qt5ct/qt5ct.conf vars;
            "matugen/pre-processed-templates/qt6ct/qt6ct.conf".source =
              pkgs.replaceVars ./dux-modular-shell/matugen/templates/pre-processed/qt6ct/qt6ct.conf vars;
          };

        fonts.fontconfig = {
          enable = true;
          defaultFonts = {
            serif = [
              "Lora"
              "Noto Serif CJK JP"
              "Noto Serif CJK SC"
              "Noto Serif CJK TC"
              "Noto Serif CJK HK"
              "Noto Serif CJK KR"
            ];
            sansSerif = [
              "Poppins"
              "Noto Sans CJK JP"
              "Noto Sans CJK SC"
              "Noto Sans CJK TC"
              "Noto Sans CJK HK"
              "Noto Sans CJK KR"
            ];
            monospace = [
              "Maple Mono NF"
              "Noto Sans Mono CJK JP"
              "Noto Sans Mono CJK SC"
              "Noto Sans Mono CJK TC"
              "Noto Sans Mono CJK HK"
              "Noto Sans Mono CJK KR"
            ];
          };
        };

        gtk = {
          enable = true;
          font = {
            name = "Poppins";
            size = 10;
          };
          gtk3.theme = {
            name = "adw-gtk3";
            package = pkgs.adw-gtk3;
          };
          gtk4.theme = config.gtk.theme;
        };

        qt = {
          enable = true;
          platformTheme = {
            name = "qtct";
            package = pkgs.qt6ct;
          };
        };

        home = {
          packages = builtins.attrValues {
            inherit (pkgs)
              corefonts
              lora
              noto-fonts-cjk-sans
              noto-fonts-cjk-serif
              poppins
              pywalfox-native
              qt6ct
              vista-fonts
              wlr-which-key
              ;
            inherit (pkgs.maple-mono) NF;
            inherit (pkgs.kdePackages) breeze;
            inherit (pkgs.libsForQt5) qt5ct;
          };
          activation = {
            dux-icons-install =
              lib.hm.dag.entryAfter [ "writeBoundary" ]
                # bash
                ''
                  PREFIX="$HOME/.local"
                  REPO_URL='https://github.com/duxlabs-dev/dux-icons.git'
                  REPO_REV='01de0dd6ceba8d6b5570a9dab116ec65d6f6169d'
                  STAMP="$PREFIX/share/dux-icons/.rev"

                  export PATH='${
                    lib.makeBinPath [
                      pkgs.git
                      pkgs.go
                      pkgs.gnumake
                    ]
                  }':"$PATH"
                  export GOTOOLCHAIN=local

                  if [ -x "$PREFIX/bin/dux-icons" ] && [ "$(cat "$STAMP" 2>/dev/null)" = "$REPO_REV" ]; then
                    echo "[?] dux-icons $REPO_REV already installed. Skipping."
                  else
                    echo '[-*-] Building and installing dux-icons CLI...'

                    TMP_DIR=$(mktemp -d)
                    trap 'rm -rf "$TMP_DIR"' EXIT

                    git -c advice.detachedHead=false clone "$REPO_URL" "$TMP_DIR"
                    git -C "$TMP_DIR" checkout "$REPO_REV"

                    make -C "$TMP_DIR" install PREFIX="$PREFIX"

                    mkdir -p "$(dirname "$STAMP")"
                    echo "$REPO_REV" > "$STAMP"
                    echo '[+] Successfully installed dux-icons CLI.'
                  fi'';
            bibata-material-cursors =
              lib.hm.dag.entryAfter [ "writeBoundary" ]
                # bash
                ''
                  OUTPUT_DIR="$HOME/.local/share/icons"
                  DARK_THEME='https://github.com/SakibShahariar/material-bibata-cursor/releases/download/v1.5.0/bibata-material-dark-v1.5.0.tar.gz'
                  LIGHT_THEME='https://github.com/SakibShahariar/material-bibata-cursor/releases/download/v1.5.0/bibata-material-light-v1.5.0.tar.gz'
                  CURL="${lib.getExe pkgs.curl}"
                  TAR="${lib.getExe pkgs.gnutar}"

                  export PATH="${
                    lib.makeBinPath [
                      pkgs.curl
                      pkgs.gnutar
                      pkgs.gzip
                    ]
                  }:$PATH"

                  if [ -n "$(find "$OUTPUT_DIR" -maxdepth 1 -type d -name "Bibata-Material-*" 2>/dev/null)" ]; then
                    echo "[?] bibata-material-cursors are already installed. Skipping."
                  else
                    echo '[-*-] Fetching and installing bibata-material-cursors...'
                    
                    mkdir -p "$OUTPUT_DIR"

                    TMP_DIR=$(mktemp -d)
                    trap 'rm -rf "$TMP_DIR"' EXIT

                    "$CURL" -sSL "$DARK_THEME" -o "$TMP_DIR/DARK_THEME.tar.gz"
                    "$TAR" -xzf "$TMP_DIR/DARK_THEME.tar.gz" -C "$TMP_DIR"
                    
                    "$CURL" -sSL "$LIGHT_THEME" -o "$TMP_DIR/LIGHT_THEME.tar.gz"
                    "$TAR" -xzf "$TMP_DIR/LIGHT_THEME.tar.gz" -C "$TMP_DIR"
                    
                    mv "$TMP_DIR"/bibata-material-dark-v1.5.0/* "$OUTPUT_DIR/"
                    mv "$TMP_DIR"/bibata-material-light-v1.5.0/* "$OUTPUT_DIR/"

                    echo "[+] Successfully installed bibata-material-cursors."
                  fi
                '';
          };
        };
      };
    };
}
