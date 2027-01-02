{
  stdenv,
  fetchurl,
  lib,
  fontconfig,
  makeWrapper,
  electron_43, # TODO: remove when electron 43 is eol; check whether nixos/nixpkgs#594743 regresses
  makeDesktopItem,
  imagemagick,
  asar,
  autoPatchelfHook,
  writeScript,
  _7zz,
  commandLineArgs ? "",
}:
let
  pname = "obsidian";
  version = "1.16.2";
  appname = "Obsidian";
  meta = {
    description = "Powerful knowledge base that works on top of a local folder of plain text Markdown files";
    homepage = "https://obsidian.md";
    downloadPage = "https://github.com/obsidianmd/obsidian-releases/releases";
    mainProgram = "obsidian";
    license = lib.licenses.obsidian;
    maintainers = with lib.maintainers; [
      conradmearns
      zaninime
      kashw2
      w-lfchen
      prince213
    ];

    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };

  versionSrcs = version': {
    x86_64-linux = fetchurl {
      url = "https://github.com/obsidianmd/obsidian-releases/releases/download/v${version'}/obsidian-${version'}.tar.gz";
      hash = "sha256-Isn7J0fOfJYOAwCHzD1vwqHkQCoJ/bguwTFIWjSFJ70=";
    };

    aarch64-linux = fetchurl {
      url = "https://github.com/obsidianmd/obsidian-releases/releases/download/v${version'}/obsidian-${version'}-arm64.tar.gz";
      hash = "sha256-1wxjDBeRGfb4kW5r3T6kGcrfLZEP4dTwYmvnTTK64Lg=";
    };

    aarch64-darwin = fetchurl {
      url = "https://github.com/obsidianmd/obsidian-releases/releases/download/v${version'}/Obsidian-${version'}.dmg";
      hash = "sha256-++FcA+IVJqVMincN5Ku7P6i5dxvbjbWmCExrDsUOyBw=";
    };
  };

  icon = fetchurl {
    url = "https://obsidian.md/images/obsidian-logo-gradient.svg";
    hash = "sha256-EZsBuWyZ9zYJh0LDKfRAMTtnY70q6iLK/ggXlplDEoA=";
  };

  desktopItem = makeDesktopItem {
    name = "md.obsidian.Obsidian";
    desktopName = "Obsidian";
    startupWMClass = "md.obsidian.Obsidian";
    comment = "Knowledge base";
    icon = "obsidian";
    exec = "obsidian %u";
    categories = [ "Office" ];
    mimeTypes = [ "x-scheme-handler/obsidian" ];
  };

  linux = stdenv.mkDerivation (finalAttrs: {
    inherit
      pname
      version
      desktopItem
      icon
      meta
      ;

    src =
      finalAttrs.passthru.srcs.${stdenv.hostPlatform.system}
        or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

    nativeBuildInputs = [
      autoPatchelfHook
      makeWrapper
      imagemagick
      asar
    ];
    # For the native get-fonts module inside app.asar, see installPhase.
    buildInputs = [
      stdenv.cc.cc.lib
      fontconfig
    ];
    installPhase = ''
      runHook preInstall
      mkdir -p $out/bin

      # Mark Obsidian's app:// scheme `corsEnabled` to fix the internal PDF
      # viewer; see https://github.com/NixOS/nixpkgs/pull/525772 for details.
      # Remove once upstream registers the scheme with `corsEnabled`.
      asar extract resources/app.asar app-src
      substituteInPlace app-src/main.js \
        --replace-fail "supportFetchAPI: true," "supportFetchAPI: true, corsEnabled: true,"
      # The font picker lists system fonts through a native module that links
      # libstdc++ and libfontconfig. Being packed in app.asar, it is out of reach
      # of the fixup phase: without patching it fails to load and Obsidian
      # silently falls back to a fixed list of Windows and macOS font names.
      autoPatchelf app-src/node_modules/get-fonts
      asar pack app-src resources/app.asar

      makeWrapper ${electron_43}/bin/electron $out/bin/obsidian \
        --add-flags $out/share/obsidian/app.asar \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform=wayland --enable-wayland-ime=true --wayland-text-input-version=3}}" \
        --add-flags ${lib.escapeShellArg commandLineArgs}
      install -m 755 -D obsidian-cli $out/bin/obsidian-cli
      install -m 444 -D resources/app.asar $out/share/obsidian/app.asar
      install -m 444 -D resources/obsidian.asar $out/share/obsidian/obsidian.asar
      install -m 444 -D "${finalAttrs.desktopItem}/share/applications/"* \
        -t $out/share/applications/
      for size in 16 24 32 48 64 128 256 512; do
        mkdir -p $out/share/icons/hicolor/"$size"x"$size"/apps
        magick -background none ${finalAttrs.icon} -resize "$size"x"$size" $out/share/icons/hicolor/"$size"x"$size"/apps/obsidian.png
      done
      runHook postInstall
    '';

    passthru = {
      srcs = versionSrcs finalAttrs.version;
      updateScript = writeScript "updater" ''
        #!/usr/bin/env nix-shell
        #!nix-shell -i bash -p curl jq common-updater-scripts
        set -eu -o pipefail
        latestVersion="$(curl -sS https://raw.githubusercontent.com/obsidianmd/obsidian-releases/master/desktop-releases.json | jq -r '.latestVersion')"
        for platform in ${toString finalAttrs.meta.platforms}; do
          update-source-version obsidian "$latestVersion" --ignore-same-version --source-key=passthru.srcs.$platform
        done
      '';
    };
  });

  darwin = stdenv.mkDerivation (finalAttrs: {
    inherit
      pname
      version
      appname
      meta
      ;

    src =
      (versionSrcs finalAttrs.version).${stdenv.hostPlatform.system}
        or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

    nativeBuildInputs = [
      makeWrapper
      _7zz
    ];
    installPhase = ''
      runHook preInstall
      mkdir -p $out/{Applications,bin}
      cp -R ${finalAttrs.appname}.app $out/Applications
      makeWrapper $out/Applications/${finalAttrs.appname}.app/Contents/MacOS/${finalAttrs.appname} $out/bin/obsidian
      makeWrapper $out/Applications/${finalAttrs.appname}.app/Contents/MacOS/obsidian-cli $out/bin/obsidian-cli
      runHook postInstall
    '';
  });
in
if stdenv.hostPlatform.isDarwin then darwin else linux
