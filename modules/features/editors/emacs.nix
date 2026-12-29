{ lib, inputs, ... }:
{
  flake-file.inputs.emacs-overlay = {
    url = lib.mkDefault "github:nix-community/emacs-overlay";
    inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
  };

  flake.modules.homeManager.options-editors =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      config = lib.mkIf config.editors.emacs.enable {
        nixpkgs.overlays = [
          (import inputs.emacs-overlay)
        ];

        programs.emacs = {
          enable = true;
          package = pkgs.emacs-git-pgtk;
          extraPackages =
            epkgs:
            builtins.attrValues {
              inherit (epkgs.treesit-grammars)
                with-all-grammars
                ;
            }
            ++ builtins.attrValues {
              inherit (epkgs)
                cape
                clojure-ts-mode
                consult
                consult-ghostel
                corfu
                diff-hl
                dslide
                elm-mode
                embark
                embark-consult
                envrc
                fish-mode
                flash
                ghostel
                haskell-mode
                indent-bars
                kdl-mode
                marginalia
                markdown-ts-appear
                meow
                neocaml
                nix-ts-mode
                nu-ts-mode
                ocaml-eglot
                olivetti
                orderless
                org-appear
                org-modern
                org-roam
                proof-general
                scala-ts-mode
                surround
                typst-preview
                vc-jj
                vertico
                ;
            }
            ++ [
              (epkgs.melpaBuild {
                pname = "consult-jj";
                version = "0.1.0";
                src = pkgs.fetchFromGitHub {
                  owner = "lanceberge";
                  repo = "consult-jj";
                  rev = "0841a0779d64720dd3acf6a32e5094d0c40459b5";
                  hash = "sha256-VXDU/NYAgOFPLd1RJwKdJX8osM0tWjxe4GNJa9yTnxg=";
                };
                files = ''(:defaults "extensions/consult-jj-embark.el" "extensions/consult-jj-diff-hl.el" "extensions/consult-jj-marginalia.el")'';
                packageRequires = builtins.attrValues {
                  inherit (epkgs)
                    consult
                    diff-hl
                    embark
                    marginalia
                    vc-jj
                    ;
                };
              })
              (epkgs.melpaBuild {
                pname = "typst-ts-mode";
                version = "0.1.0";
                src = pkgs.fetchFromGitea {
                  domain = "codeberg.org";
                  owner = "meow_king";
                  repo = "typst-ts-mode";
                  rev = "5fc2e73e0391903272509452d5c12e3104face99";
                  hash = "sha256-hRx2gs5DZtqnLrmIC/sJPzG2sc/TJvXQWbOBzYs7GUg=";
                };
              })
              (epkgs.melpaBuild {
                pname = "meow-ghostel";
                version = "0.1.0";
                src = pkgs.fetchFromGitHub {
                  owner = "dakra";
                  repo = "meow-ghostel";
                  rev = "4112e6839c0044b2cfedbc81e1ca1693c4c4f255";
                  hash = "sha256-0jR8ZNvWRhafjrLrNllDuQ2scANHaiVmNVxiQ3BrzsU=";
                };
                packageRequires = builtins.attrValues {
                  inherit (epkgs)
                    ghostel
                    meow
                    ;
                };
              })
            ];
        };

        services.emacs = {
          enable = true;
          client.enable = true;
          defaultEditor = true;
          startWithUserSession = "graphical";
        };

        home.packages = builtins.attrValues {
          inherit (pkgs)
            rassumfrassum
            ;
        };

        "xdg".configFile = {
          "emacs/init.el".source = ./emacs/init.el;
          "emacs/early-init.el".source = ./emacs/early-init.el;
        };
      };
    };
}
