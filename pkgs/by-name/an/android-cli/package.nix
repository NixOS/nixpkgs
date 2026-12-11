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
  version = "1.1.17123800";
  platformData = {
    x86_64-linux = fetchurl {
      url = "https://dl.google.com/android/cli/${version}/linux_x86_64/android-cli";
      hash = "sha256-E1Dk8YIBW4M/Xp6AynzejRT59geNEQ1E+++HshVWyT8=";
    };
    aarch64-linux = fetchurl {
      url = "https://dl.google.com/android/cli/${version}/linux_arm64/android-cli";
      hash = "sha256-quCFDc/fdTB7ynD2+U3/+3WuvaNEH8TRnfrrHsBrRtw=";
    };
    aarch64-darwin = fetchurl {
      url = "https://dl.google.com/android/cli/${version}/darwin_arm64/android-cli";
      hash = "sha256-sE4Mpa2cqavV7zNqnPZZmSrCNEHQ6v76Akegq9eKzoM=";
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
<<<<<<< HEAD
<<<<<<< HEAD
      latestVersion="$(curl -sS https://developer.android.com/tools/agents/android-cli/release-notes.md.txt | grep -E "^## Version" | head -n1 | cut -d' ' -f3 | cut -d- -f3-)"
=======
<<<<<<< HEAD
      latestVersion="$(curl -sS https://developer.android.com/tools/agents/android-cli/release-notes.md.txt | grep -E "^## Version" | head -n1 | cut -d' ' -f3 | cut -d- -f3-)"
=======
      latestVersion="$(curl -sS https://dl.google.com/android/cli/latest/linux_x86_64/METADATA | grep "^version=" | cut -d'=' -f2)"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      latestVersion="$(curl -sS https://dl.google.com/android/cli/latest/linux_x86_64/METADATA | grep "^version=" | cut -d'=' -f2)"
=======
      latestVersion="$(curl -sS https://developer.android.com/tools/agents/android-cli/release-notes.md.txt | grep -E "^## Version" | head -n1 | cut -d' ' -f3 | cut -d- -f3-)"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
