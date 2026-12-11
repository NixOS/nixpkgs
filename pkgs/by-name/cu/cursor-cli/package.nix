{
  lib,
  fetchurl,
  stdenv,
  autoPatchelfHook,
  zlib,
}:

let
  inherit (stdenv) hostPlatform;
  sources = {
    x86_64-linux = fetchurl {
      url = "https://downloads.cursor.com/lab/2026.12.10-bbb5732/linux/x64/agent-cli-package.tar.gz";
      hash = "sha256-BcxGCdQVuJ0u8IdznZjAjBzvjgH5b/r46tdmurd5TfU=";
    };
    aarch64-linux = fetchurl {
      url = "https://downloads.cursor.com/lab/2026.12.10-bbb5732/linux/arm64/agent-cli-package.tar.gz";
      hash = "sha256-hnECqMBj8d/5MzxEPrfwSkw6RGuumk8DIn1jr6cDlcw=";
    };
    aarch64-darwin = fetchurl {
      url = "https://downloads.cursor.com/lab/2026.12.10-bbb5732/darwin/arm64/agent-cli-package.tar.gz";
      hash = "sha256-z1D/113RRoK+l8ywPHSCxoOv6rArSC+5zucM+1YCY38=";
    };
  };
in
stdenv.mkDerivation {
  pname = "cursor-cli";
  version = "0-unstable-2026-12-10";

  src = sources.${hostPlatform.system};

  buildInputs = lib.optionals hostPlatform.isLinux [
    zlib
  ];

  nativeBuildInputs = lib.optionals hostPlatform.isLinux [
    autoPatchelfHook
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/cursor-agent
    cp -r * $out/share/cursor-agent/
    ln -s $out/share/cursor-agent/cursor-agent $out/bin/cursor-agent

    runHook postInstall
  '';

  passthru = {
    inherit sources;
    updateScript = ./update.sh;
  };

  meta = {
    description = "Cursor CLI";
    homepage = "https://cursor.com/cli";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      sudosubin
      andrewbastin
    ];
    platforms = builtins.attrNames sources;
    mainProgram = "cursor-agent";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
