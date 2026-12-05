{
  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    let
      version = "2026.50.0";
      sources = {
        "x86_64-linux" = {
          url = "https://download.ladybird.org/linux/${version}/ladybird-${version}-Linux-x86_64.AppImage";
          hash = "sha256-Tx/sOV7BBR0L640os0KZ9xYVX2KdNyivOrn9x2lVeUY=";
        };
        "aarch64-linux" = {
          url = "https://download.ladybird.org/linux/${version}/ladybird-${version}-Linux-aarch64.AppImage";
          hash = "sha256-jcu2B0p8jWBPlnEU/7gA96apiwDU9X1N/vnhWT1ITu8=";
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
