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
      url = "https://downloads.cursor.com/lab/2026.12.15-99da7c2/linux/x64/agent-cli-package.tar.gz";
      hash = "sha256-r2d3DOiOIL2Scaz59y8rc0qoobTS07VXaRNYztHEY0M=";
    };
    aarch64-linux = fetchurl {
      url = "https://downloads.cursor.com/lab/2026.12.15-99da7c2/linux/arm64/agent-cli-package.tar.gz";
      hash = "sha256-mgBG7PEmmz9Y4iVKwjKfJpTkDG7MGClDRZfwv4vzfDw=";
    };
    aarch64-darwin = fetchurl {
      url = "https://downloads.cursor.com/lab/2026.12.15-99da7c2/darwin/arm64/agent-cli-package.tar.gz";
      hash = "sha256-0rOhWHdv8ygXZyzOKOUWv5oNDlicfuN+k/9cfPbxqd0=";
    };
  };
in
stdenv.mkDerivation {
  pname = "cursor-cli";
  version = "0-unstable-2026-12-15";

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
