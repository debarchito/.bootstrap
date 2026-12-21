{
  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    let
      version = "2026.51.2";
      sources = {
        "x86_64-linux" = {
          url = "https://download.ladybird.org/linux/${version}/ladybird-${version}-Linux-x86_64.AppImage";
          hash = "sha256-Tgv/c/w23ULVpial1W1JELLS4F7Oe/+Nqeupv5mNWj0=";
        };
        "aarch64-linux" = {
          url = "https://download.ladybird.org/linux/${version}/ladybird-${version}-Linux-aarch64.AppImage";
          hash = "sha256-Z6p4U3TS01f24zELO07QskhAHPyI6tgfQlORqcsqK70=";
        };
      };
    in
    {
      packages = lib.optionalAttrs (sources ? ${system}) {
        ladybird =
          let
            src = pkgs.fetchurl {
              inherit (sources.${system}) url hash;
            };
            appimageContents = pkgs.appimageTools.extract {
              pname = "Ladybird";
              inherit version src;
            };
          in
          pkgs.appimageTools.wrapType2 {
            pname = "Ladybird";
            inherit version src;
            extraInstallCommands =
              # bash
              ''
                export INSTALL='${lib.getExe' pkgs.coreutils "install"}'

                "$INSTALL" -m 444 -D ${appimageContents}/org.ladybird.Ladybird.desktop $out/share/applications/org.ladybird.Ladybird.desktop
                "$INSTALL" -m 444 -D ${appimageContents}/org.ladybird.Ladybird.svg $out/share/icons/hicolor/scalable/apps/org.ladybird.Ladybird.svg

                substituteInPlace $out/share/applications/org.ladybird.Ladybird.desktop \
                  --replace 'Exec=AppRun' 'Exec=Ladybird'
              '';
          };
      };
    };
}
