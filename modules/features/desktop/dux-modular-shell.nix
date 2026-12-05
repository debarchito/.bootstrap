{
  inputs,
  lib,
  moduleWithSystem,
  ...
}:
{
  flake-file.inputs = {
    dms = {
      url = lib.mkDefault "github:duxlabs-dev/dux-shell";
      inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
    };
    dgop = {
      url = lib.mkDefault "github:duxlabs-dev/dux-gop";
      inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
    };
    dsearch = {
      url = lib.mkDefault "github:duxlabs-dev/dux-search";
      inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
    };
    dfiles = {
      url = lib.mkDefault "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
    };
    dcal = {
      url = lib.mkDefault "github:duxlabs-dev/dux-calendar";
      inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
    };
  };

  flake.modules.homeManager.options-desktop = moduleWithSystem (
    { system, ... }:
    { config, pkgs, ... }:
    {
      imports = [
        inputs.dms.homeModules.niri
        inputs.dms.homeModules.dank-material-shell
        inputs.dsearch.homeModules.default
        inputs.dfiles.homeModules.default
        inputs.dcal.homeModules.default
      ];

      config =
        let
          dankPlugins = {
            calculator = {
              rev = "de63b2a40b823d6c08fb17dcf772251cf697e1e6";
              hash = "sha256-F03y+758ISswbJ4SquIza4yD4dvgSVQTe/YFeB0MWIg=";
            };
            commandRunner = {
              rev = "15975a120e36788b072bfee43ebe3edff1502f4f";
              hash = "sha256-3lIvO2Zr1l5TCFZV/AmnL7CiApb2JHA4OXLT5l/eSk0=";
            };
            emojiLauncher = {
              rev = "cd7bbba76c0d9b8da65337de5125659846e1ce5c";
              hash = "sha256-pTXb+f5mHgRkfLHlXrp/QJXP8156VgzQ13kXv8a0rto=";
            };
            niriWindows = {
              rev = "92855e83c70ba8f5134b3c56fae5b97d0ae7587f";
              hash = "sha256-aN5O9gJYJm1exNCeBkpqGOfnybf7HryZdyHLGoEE0P4=";
            };
            webSearch = {
              rev = "b4af103bb915c90eeb28a50de27389e461355a23";
              hash = "sha256-epMVmRfYyOKKnhdPQqcnsogX0H7hv42FNhzGvgQCcZM=";
            };
          };

          officialDMSRepository = pkgs.fetchFromGitHub {
            owner = "debarchito";
            repo = "dux-plugins";
            rev = "f1a7714d97cca1da09d08ab488499a8d8a23794c";
            hash = "sha256-xdrjkkaByuyUFypgMLKdKs+9y0RdzqI1JTeUnx1lqp4=";
          };

          officialDMSPlugins = [
            "DankHooks"
            "DankKDEConnect"
            "DankNotepadModule"
          ];

          dankPinentryRepository = pkgs.fetchFromGitHub {
            owner = "debarchito";
            repo = "dankPinentry";
            rev = "02df8bceb651bdbc5fdc7a07b5f6f19e60c3906a";
            hash = "sha256-TmaRMZEHLatEjV5dIZqgEJMdqcK8CtG5mL++vWVlckg=";
          };

          dankPinentryPlugins = [
            "plugin"
          ];
        in
        lib.mkIf (config.desktop.niri.enable && config.desktop.niri.dms.enable) {
          nixpkgs.overlays = [
            (_: _: {
              dgop = inputs.dgop.packages.${system}.default;
            })
          ];

          programs = {
            dank-material-shell = {
              enable = true;
              niri.includes.enable = false;
              plugins =
                (lib.mapAttrs (name: value: {
                  src = pkgs.fetchFromGitHub {
                    owner = "debarchito";
                    repo = name;
                    inherit (value) rev hash;
                  };
                }) dankPlugins)
                // (lib.genAttrs officialDMSPlugins (name: {
                  src = "${officialDMSRepository}/${name}";
                }))
                // (lib.genAttrs dankPinentryPlugins (name: {
                  src = "${dankPinentryRepository}/${name}";
                }));
            };
            dsearch.enable = true;
            dux-files.enable = true;
            dank-calendar.enable = true;
          };

          home.packages = builtins.attrValues {
            inherit (pkgs)
              dgop
              ;
          };

          xdg.configFile = {
            "DankMaterialShell/settings.json".source = ./dux-modular-shell/settings.json;
            "DankMaterialShell/plugin_settings.json".source = ./dux-modular-shell/plugin_settings.json;
          };
        };
    }
  );
}
