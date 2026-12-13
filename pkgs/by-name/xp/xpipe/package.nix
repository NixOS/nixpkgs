{
  stdenvNoCC,
  lib,
  fetchurl,
  makeDesktopItem,
  autoPatchelfHook,
  zlib,
  fontconfig,
  udev,
  gtk3,
  freetype,
  alsa-lib,
  makeShellWrapper,
  libx11,
  libxext,
  libxdamage,
  libxfixes,
  libxcb,
  libxcomposite,
  libxcursor,
  libxi,
  libxrender,
  libxtst,
  libxxf86vm,
  util-linux,
  xdg-utils,
  hicolor-icon-theme,
}:

let
  inherit (stdenvNoCC.hostPlatform) system;
  throwSystem = throw "Unsupported system: ${system}";

  # Keep this setup to easily add more arch support in the future
  arch =
    {
      x86_64-linux = "x86_64";
    }
    .${system} or throwSystem;

  hash =
    {
      x86_64-linux = "sha256-4BlBjH6diBP2/IwC3DBDR0Pm+6OXp4QVExJz+Fuxmvg=";
    }
    .${system} or throwSystem;

  displayname = "XPipe";

  extraPath = lib.makeBinPath [
    util-linux
    xdg-utils
  ];

  libraryPath = lib.makeLibraryPath [
    fontconfig
    gtk3
    udev
  ];

in
stdenvNoCC.mkDerivation rec {
  pname = "xpipe";
  version = "25.2";

  src = fetchurl {
    url = "https://github.com/xpipe-io/xpipe/releases/download/${version}/xpipe-portable-linux-${arch}.tar.gz";
    inherit hash;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeShellWrapper
  ];

  dontConfigure = true;
  dontBuild = true;

  # Ignore libavformat dependencies as we don't need them
  autoPatchelfIgnoreMissingDeps = true;

  buildInputs = [
    fontconfig
    zlib
    udev
    freetype
    gtk3
    alsa-lib
    libx11
    libxext
    libxdamage
    libxfixes
    libxcb
    libxcomposite
    libxcursor
    libxi
    libxrender
    libxtst
    libxxf86vm
    util-linux
    xdg-utils
    hicolor-icon-theme
  ];

  desktopItem = makeDesktopItem {
    categories = [ "Network" ];
    comment = "Your entire server infrastructure at your fingertips";
    desktopName = displayname;
    exec = "/opt/${pname}/bin/xpipe open %U";
    genericName = "Shell connection hub";
    icon = "/opt/${pname}/logo.png";
    name = displayname;
    mimeTypes = [
      "x-scheme-handler/xpipe"
      "x-scheme-handler/ssh"
      "x-scheme-handler/sftp"
      "x-scheme-handler/s3"
    ];
  };

  installPhase = ''
    runHook preInstall

    pkg="${pname}"
    mkdir -p $out/opt/$pkg
    cp -r ./ $out/opt/$pkg

    mkdir -p "$out/bin"
    ln -s "$out/opt/$pkg/bin/xpipe" "$out/bin/$pkg"

    mkdir -p "$out/share/applications"
    cp -r "${desktopItem}/share/applications/" "$out/share/"

    substituteInPlace "$out/share/applications/${displayname}.desktop" --replace-fail "Exec=" "Exec=$out"
    substituteInPlace "$out/share/applications/${displayname}.desktop" --replace-fail "Icon=" "Icon=$out"

    mv "$out/opt/$pkg/bin/xpiped" "$out/opt/$pkg/bin/xpiped_raw"
    mv "$out/opt/$pkg/lib/app/xpiped.cfg" "$out/opt/$pkg/lib/app/xpiped_raw.cfg"
    mv "$out/opt/$pkg/scripts/xpiped_debug.sh" "$out/opt/$pkg/scripts/xpiped_debug_raw.sh"

    makeShellWrapper "$out/opt/$pkg/bin/xpiped_raw" "$out/opt/$pkg/bin/xpiped" \
      --prefix LD_LIBRARY_PATH : "${libraryPath}" \
      --prefix PATH : "${extraPath}" \
      --set XPIPE_EXTRA_PATH "${extraPath}"

    makeShellWrapper "$out/opt/$pkg/scripts/xpiped_debug_raw.sh" "$out/opt/$pkg/scripts/xpiped_debug.sh" \
      --prefix LD_LIBRARY_PATH : "${libraryPath}" \
      --prefix PATH : "${extraPath}" \
      --set XPIPE_EXTRA_PATH "${extraPath}"

    runHook postInstall
  '';

  meta = {
    description = "Cross-platform shell connection hub and remote file manager";
    homepage = "https://github.com/xpipe-io/${pname}";
    downloadPage = "https://github.com/xpipe-io/${pname}/releases/latest";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    changelog = "https://github.com/xpipe-io/${pname}/releases/tag/${version}";
    license = [
      lib.licenses.asl20
      lib.licenses.unfree
    ];
    maintainers = with lib.maintainers; [ crschnick ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "xpipe";
  };
}
