{
  lib,
  stdenvNoCC,
  stdenv,
  fetchurl,
  unzip,
  patchelf,
  cctools,
  rcodesign,
  darwin,
  bootstrapVersion,
  bootstrapAssets,
}:

let
  inherit (stdenv) hostPlatform;
  bootstrapPlatformKey = hostPlatform.system + lib.optionalString hostPlatform.isMusl "-musl";
  bootstrapAsset = bootstrapAssets.${bootstrapPlatformKey};
in
stdenvNoCC.mkDerivation {
  pname = "bun-bootstrap";
  version = bootstrapVersion;

  src = fetchurl {
    url = "https://github.com/oven-sh/bun/releases/download/bun-v${bootstrapVersion}/${bootstrapAsset.name}.zip";
    inherit (bootstrapAsset) hash;
  };
  sourceRoot = bootstrapAsset.name;

  strictDeps = true;
  nativeBuildInputs = [
    unzip
  ]
  ++ lib.optional hostPlatform.isLinux patchelf
  ++ lib.optionals hostPlatform.isDarwin [
    cctools
    rcodesign
  ];
  buildInputs = lib.optional hostPlatform.isDarwin darwin.ICU;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bun "$out/bin/bun"

    runHook postInstall
  '';

  postFixup =
    lib.optionalString hostPlatform.isLinux ''
      patchelf --set-interpreter '${stdenv.cc.bintools.dynamicLinker}' "$out/bin/bun"
    ''
    + lib.optionalString hostPlatform.isDarwin ''
      '${lib.getExe' cctools "${cctools.targetPrefix}install_name_tool"}' \
        "$out/bin/bun" \
        -change /usr/lib/libicucore.A.dylib \
        '${lib.getLib darwin.ICU}/lib/libicucore.A.dylib'
      '${lib.getExe rcodesign}' sign \
        --code-signature-flags linker-signed \
        "$out/bin/bun"
    '';

  meta = {
    mainProgram = "bun";
    license = lib.licenses.AND [
      lib.licenses.mit
      lib.licenses.lgpl21Only
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
