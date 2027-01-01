{
  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    let
      version = rec {
        value = "7.86";
        major = "${builtins.head (lib.splitString "." value)}.x";
        slug = lib.replaceString "." "" value;
      };
      sources = {
        "x86_64-linux" = {
          url = "https://www.reaper.fm/files/${version.major}/reaper${version.slug}_linux_x86_64.tar.xz";
          hash = "sha256-wvnYYWvR3GF1mTuCRR4cbjUsZ2Hnrm1yQAo/PfsDvts=";
          swell = {
            url = "https://github.com/GoranKovac/Wayland-Swell/releases/download/20261226-1/libSwell_native_20261226-1.zip";
            hash = "sha256-yBlLAwYvfCfEodvR7ht9499oaNG9BHoyfMIDVuh7SNw=";
          };
        };
        "aarch64-linux" = {
          url = "https://www.reaper.fm/files/${version.major}/reaper${version.slug}_linux_aarch64.tar.xz";
          hash = "sha256-WzO1HbXawfdBcrRJ63Zbl3jfTb3LFk2TCpR9jLNHZlY=";
        };
      };
      hasSwell = sources.${system} ? swell;
      runtimeLibs = [
        pkgs.pipewire.jack
      ]
      ++ lib.optionals hasSwell (
        with pkgs;
        [
          cairo
          fontconfig
          freetype
          gdk-pixbuf
          glib
          gtk3
          libdecor
          libepoxy
          libGL
          libx11
          libxcb
          libxcb-image
          libxcb-keysyms
          libxcb-render-util
          libxcb-wm
          libxkbcommon
          pango
          wayland
        ]
      );
      reaperUnwrapped = pkgs.reaper.overrideAttrs (oldAttrs: {
        version = version.value;
        src = pkgs.fetchurl {
          inherit (sources.${system}) url hash;
        };
        patchelfFlags = (oldAttrs.patchelfFlags or [ ]) ++ [
          "--page-size"
          "2097152"
        ];
        postInstall =
          (oldAttrs.postInstall or "")
          + lib.optionalString hasSwell ''
            ${lib.getExe pkgs.unzip} -o ${pkgs.fetchurl sources.${system}.swell} libSwell.so -d $out/opt/REAPER
          '';
      });
    in
    {
      packages = lib.optionalAttrs (sources ? ${system}) {
        reaper = pkgs.symlinkJoin {
          name = "reaper-${version.value}";
          paths = [ reaperUnwrapped ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/reaper \
              --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
          '';
          inherit (reaperUnwrapped) meta;
        };
      };
    };
}
