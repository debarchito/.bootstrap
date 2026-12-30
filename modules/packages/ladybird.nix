{
  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    let
      version = "2026.53.1";
      sources = {
        "x86_64-linux" = {
          url = "https://download.ladybird.org/linux/${version}/ladybird-${version}-Linux-x86_64.AppImage";
          hash = "sha256-0u1XhC8RYDfJAJuyBbwBU6a7SqJBNi4EziIjjYC7qx4=";
        };
        "aarch64-linux" = {
          url = "https://download.ladybird.org/linux/${version}/ladybird-${version}-Linux-aarch64.AppImage";
          hash = "sha256-d9vIah1rArRJLp+Q5lR4vwpSoGjoQLdnACj7+vRunfg=";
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
