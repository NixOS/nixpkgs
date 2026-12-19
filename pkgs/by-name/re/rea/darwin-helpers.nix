{
  lib,
  stdenv,
  swift,
  src,
  version,
}:

stdenv.mkDerivation {
  pname = "rea-darwin-helpers";
  inherit src version;

  strictDeps = true;
  nativeBuildInputs = [ swift ];
  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    swiftc -O -parse-as-library -target ${stdenv.hostPlatform.swift.triple} \
      bridge/process/ProcessRunTokenReader.swift \
      bridge/process/ProcessRunTokenReaderMain.swift \
      -o rea-process-token-reader

    ln -s "$PWD/bridge/native/ReaNativeUI.swift" main.swift
    swiftc -O -target ${stdenv.hostPlatform.swift.triple} bridge/native/NativeUIChildren.swift \
      bridge/native/NativeUIValues.swift main.swift -o rea-native-ui
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 rea-process-token-reader "$out/bin/rea-process-token-reader"
    install -Dm755 rea-native-ui "$out/bin/rea-native-ui"
    runHook postInstall
  '';

  meta = {
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
  };
}
