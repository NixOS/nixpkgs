{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  nodejs_24,
  python3,
}:

let
  sources = lib.importJSON ./sources.json;
  inherit (sources) version;
  arch =
    {
      x86_64-linux = "x64";
      aarch64-linux = "arm64";
    }
    .${stdenv.hostPlatform.system};
  launcher = fetchurl {
    url = "https://raw.githubusercontent.com/libredb/libredb-studio/${version}/packaging/linux/libredb-studio";
    hash = sources.launcher;
  };
in
stdenvNoCC.mkDerivation {
  pname = "libredb-studio";
  inherit version;

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/libredb/libredb-studio/releases/download/${version}/libredb-studio-standalone-${version}-linux-${arch}.tar.gz";
    hash = sources.${arch};
  };

  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;
  # Studio verifies the digest of each bundled provider at startup.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/libredb-studio" "$out/bin"
    cp -a . "$out/lib/libredb-studio/"
    substitute ${launcher} "$out/lib/libredb-studio/launch" \
      --replace-fail '#!/bin/sh' '#!${stdenv.shell}' \
      --replace-fail '/usr/lib/libredb-studio' "$out/lib/libredb-studio" \
      --replace-fail '"$LIBREDB_STUDIO_HOME/node/bin/node"' '"${lib.getExe nodejs_24}"'
    chmod +x "$out/lib/libredb-studio/launch"
    makeWrapper "$out/lib/libredb-studio/launch" "$out/bin/libredb-studio" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ stdenv.cc.cc.lib ]}"
    runHook postInstall
  '';

  passthru.updateScript = [
    (lib.getExe python3)
    ./update.py
  ];

  meta = {
    description = "Web-based database IDE";
    homepage = "https://libredb.org";
    changelog = "https://github.com/libredb/libredb-studio/releases/tag/${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = with lib.maintainers; [
      aviraL27
      cevheri
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "libredb-studio";
  };
}
