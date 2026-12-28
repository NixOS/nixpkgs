{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  writeScript,
}:

let
  version = "1.1.17205650";
  platformData = {
    x86_64-linux = fetchurl {
      url = "https://dl.google.com/android/cli/${version}/linux_x86_64/android-cli";
      hash = "sha256-shL9FHIfTY6zhNpykBIwVGvGcneiEesfQe8y+WSJaYE=";
    };
    aarch64-linux = fetchurl {
      url = "https://dl.google.com/android/cli/${version}/linux_arm64/android-cli";
      hash = "sha256-aJyPnqjqjZi9YoQK5eGCaKozK6ghmwFWUUgo0pOuGFo=";
    };
    aarch64-darwin = fetchurl {
      url = "https://dl.google.com/android/cli/${version}/darwin_arm64/android-cli";
      hash = "sha256-fg3ShLTw5h1xXYfjOQX3ermgSislZ88S8PVqmeSKqfY=";
    };
  };

in
stdenv.mkDerivation (finalAttrs: {
  pname = "android-cli";
  inherit version;

  strictDeps = true;
  __structuredAttrs = true;

  src =
    platformData.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  dontUnpack = true;

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
  ];

  buildInputs = lib.optionals (with stdenv.hostPlatform; isLinux && isAarch64) [
    stdenv.cc.cc.lib
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -m755 -D $src $out/bin/android
    runHook postInstall
  '';

  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];

  doInstallCheck = true;

  versionCheckKeepEnvironment = [ "HOME" ];

  passthru = {
    inherit platformData;
    updateScript = writeScript "updater" ''
      #!/usr/bin/env nix-shell
      #!nix-shell -i bash -p curl gnugrep coreutils common-updater-scripts
      set -eu -o pipefail
      latestVersion="$(curl -sS https://dl.google.com/android/cli/latest/linux_x86_64/METADATA | grep "^version=" | cut -d'=' -f2)"
      for platform in ${toString finalAttrs.meta.platforms}; do
        update-source-version android-cli "$latestVersion" --ignore-same-version --source-key=passthru.platformData.$platform
      done
    '';
  };

  meta = with lib; {
    description = "Android Command-Line Tool (CLI) by Google";
    homepage = "https://developer.android.com/tools/agents/android-cli";
    license = licenses.unfree;
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
    maintainers = with maintainers; [ kirillrdy ];
    teams = with teams; [ android ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "android";
  };
})
