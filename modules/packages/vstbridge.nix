{ inputs, ... }:
{
  flake-file.inputs = {
    vstbridge-src = {
      url = "github:rations/vstbridge/v0.0.8";
      flake = false;
    };
    ara-api-src = {
      url = "github:Celemony/ARA_API/65ec5c43b943a48cb5446f448a0492db6af8534b";
      flake = false;
    };
  };

  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        vstbridge =
          let
            version = "0.0.8";
            wine = pkgs.wineWow64Packages.staging;
          in
          pkgs.stdenv.mkDerivation {
            pname = "vstbridge";
            inherit version;

            src = inputs.vstbridge-src;
            sourceRoot = "source/vstbridge";

            postUnpack = pkgs.yabridge.postUnpack + ''
              cp -R --no-preserve=mode,ownership ${inputs.ara-api-src} "$sourceRoot/subprojects/ara_api"
            '';

            postPatch = ''
              patchShebangs .
              for p in asio bitsery clap function2 ghc_filesystem ara_api; do
                cp subprojects/packagefiles/$p/* subprojects/$p/
              done
              patch -d subprojects/ara_api -p1 < subprojects/packagefiles/ara_api-call.patch

              substituteInPlace cross-wine.conf \
                --replace-fail winegcc-stable winegcc \
                --replace-fail wineg++-stable wineg++

              substituteInPlace src/common/notifications.cpp \
                --replace-fail '"libdbus-1.so.3"' '"${lib.getLib pkgs.dbus}/lib/libdbus-1.so.3"'

              substituteInPlace src/chainloader/utils.cpp \
                --replace-fail 'vstbridge_host_path->parent_path()' \
                  'fs::canonical(*vstbridge_host_path).parent_path()'

              substituteInPlace src/common/process.cpp \
                --replace-fail 'std::vector<fs::path> search_path = split_path(path_env);' \
                  "std::vector<fs::path> search_path = split_path(path_env); search_path.push_back(\"$out/share/vstbridge\");"

              substituteInPlace tools/vstbridgectl/src/config.cpp \
                --replace-fail '"/usr/lib",' "\"$out/share/vstbridge\", \"/usr/lib\","

              deps=tools/vstbridgectl/deps
              mkdir -p $deps
              cp -R --no-preserve=mode ${pkgs.cli11.src} $deps/cli11
              cp -R --no-preserve=mode ${pkgs.nlohmann_json.src} $deps/nlohmann
              cp -R --no-preserve=mode ${pkgs.tomlplusplus.src} $deps/tomlplusplus
              mkdir -p $deps/{cli11,nlohmann,tomlplusplus}/.git
            '';

            nativeBuildInputs = [
              pkgs.meson
              pkgs.ninja
              pkgs.pkg-config
              pkgs.wrapGAppsHook3
              wine
            ];

            buildInputs = [
              pkgs.libxcb
              pkgs.dbus
              pkgs.gtk3
            ];

            mesonFlags = [
              "--cross-file"
              "cross-wine.conf"
              "-Dbitbridge=false"
              "-Dtomlplusplus:generate_cmake_config=false"
            ];

            postBuild = ''
              make -C ../tools/vstbridgectl -j$NIX_BUILD_CORES \
                build/vstbridgectl build/vstbridgectl-gtk
            '';

            installPhase = ''
              runHook preInstall

              mkdir -p $out/share/vstbridge
              cp vstbridge-host.exe{,.so} \
                libvstbridge{,-chainloader}-{vst2,vst3,clap}.so \
                $out/share/vstbridge/

              install -Dm755 -t $out/bin \
                ../tools/vstbridgectl/build/vstbridgectl{,-gtk}
              ln -s $out/share/vstbridge/vstbridge-host.exe{,.so} $out/bin/
              install -Dm644 -t $out/share/applications \
                ../tools/vstbridgectl/vstbridgectl-gtk.desktop

              runHook postInstall
            '';

            dontWrapGApps = true;

            preFixup = ''
              gappsWrapperArgs+=(--set-default WINELOADER ${wine}/bin/wine)
            '';

            postFixup = ''
              substituteInPlace $out/share/vstbridge/vstbridge-host.exe \
                --replace-fail 'WINELOADER="wine"' 'WINELOADER="${wine}/bin/wine"'

              wrapGApp $out/bin/vstbridgectl
              wrapGApp $out/bin/vstbridgectl-gtk
            '';

            passthru = { inherit wine; };

            meta.mainProgram = "vstbridgectl";
          };
      };
    };
}
