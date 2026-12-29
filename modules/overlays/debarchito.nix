{
  lib,
  inputs,
  moduleWithSystem,
  ...
}:
{
  flake-file.inputs.nixpkgs-1.url = lib.mkDefault "github:nixos/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6";

  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    };

  flake.modules.nixos.users-debarchito = moduleWithSystem (
    { self', ... }:
    {
      nixpkgs.overlays = [
        (_: prev: {
          inherit (self'.packages)
            nix-output-monitor
            waydroid-choose-gpu
            waydroid-script
            ;
        })
      ];
    }
  );

  flake.modules.homeManager.users-debarchito = moduleWithSystem (
    { self', ... }:
    {
      nixpkgs.overlays = [
        (_: prev: {
          inherit (self'.packages)
            blender
            bottles
            calculate-hash-section
            generate
            helium
            helix
            ladybird
            neuralrack
            niri-bibata-cursor-writer
            nix-output-monitor
            pinentry-dms
            prismlauncher
            prismlauncher-unwrapped
            pywalfox-native
            qt6ct
            ratatouille
            reaper
            sioyek
            tone3000
            vstbridge
            wiiudownloader
            ;
        })
      ];
    }
  );
}
