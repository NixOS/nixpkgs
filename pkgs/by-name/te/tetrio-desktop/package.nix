{
  stdenv,
  lib,
  fetchzip,
  dpkg,
  makeWrapper,
  addDriverRunpath,
  electron,
  _7zz,
  withTetrioPlus ? false,
  tetrio-plus,
}:

let
  inherit (stdenv.hostPlatform) isDarwin system;

  version = "11";

  srcs = {
    x86_64-linux = fetchzip {
      url = "https://tetr.io/about/desktop/builds/${version}/TETR.IO%20Setup.deb";
      hash = "sha256-/PYQXtzcIdAdJGycrrRDSsNPmPHehOGdFY2YdVv02Lc=";
      nativeBuildInputs = [ dpkg ];
    };
    aarch64-darwin = fetchzip {
      url = "https://tetr.io/about/desktop/builds/${version}/TETR.IO%20Setup%20arm64.dmg";
      hash = "sha256-KDWE+cizUwH6nZeu4gUYrqZnqwu1AaddKFjObHF+yus=";
      nativeBuildInputs = [ _7zz ];
      stripRoot = false;
      # remove symlink into build directory
      postFetch = ''
        rm "$out/Applications"
      '';
    };
  };
in
stdenv.mkDerivation {
  pname = "tetrio-desktop";
  inherit version;

  src = srcs.${system} or (throw "Unsupported system: ${system}");

  nativeBuildInputs = lib.optionals (!isDarwin) [ makeWrapper ];

  installPhase =
    if isDarwin then
      ''
        runHook preInstall

        mkdir -p "$out/Applications"
        cp -R TETR.IO.app "$out/Applications"

        ${lib.optionalString withTetrioPlus ''
          cp ${tetrio-plus} "$out/Applications/TETR.IO.app/Contents/Resources/app.asar"
        ''}

        runHook postInstall
      ''
    else
      let
        asarPath = if withTetrioPlus then tetrio-plus else "opt/TETR.IO/resources/app.asar";
      in
      ''
        runHook preInstall

        mkdir -p $out
        cp -r usr/share/ $out

        mkdir -p $out/share/TETR.IO/
        cp ${asarPath} $out/share/TETR.IO/app.asar

        substituteInPlace $out/share/applications/TETR.IO.desktop \
          --replace-fail "Exec=/opt/TETR.IO/TETR.IO" "Exec=$out/bin/tetrio" \
          --replace-fail "StartupWMClass=TETR.IO" "StartupWMClass=tetrio-desktop"

        runHook postInstall
      '';

  postFixup = lib.optionalString (!isDarwin) ''
    makeShellWrapper '${lib.getExe electron}' $out/bin/tetrio \
      --prefix LD_LIBRARY_PATH : ${addDriverRunpath.driverLink}/lib \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags $out/share/TETR.IO/app.asar
  '';

  meta = {
    changelog = "https://tetr.io/about/desktop/history/";
    description = "Desktop client for TETR.IO, an online stacker game";
    downloadPage = "https://tetr.io/about/desktop/";
    homepage = "https://tetr.io";
    license = lib.licenses.unfree;
    longDescription = ''
      TETR.IO is a free-to-win modern yet familiar online stacker.
      Play multiplayer games against friends and foes all over the world, or claim a spot on the leaderboards - the stacker future is yours!
    '';
    mainProgram = "tetrio";
    mainDarwinApp = "TETR.IO.app";
    maintainers = with lib.maintainers; [
      huantian
      anish
      rozodru
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
  };
}
