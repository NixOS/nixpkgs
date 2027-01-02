{
  lib,
  stdenv,
  autoPatchelfHook,
  aws-lc,
  cargo,
  darwin,
  electron_45,
  libpulseaudio,
  makeBinaryWrapper,
  nodejs-slim,
  openssl,
  pipewire,
  pkg-config,
  pnpm_12,
  pnpmConfigHook,
  rustPlatform,
  rustc,
  sable-next-unwrapped,
  sqlcipher,
}:

let
  electron = electron_45;
  inherit (stdenv.hostPlatform) isDarwin isLinux;
  resourcesDir = if isDarwin then "Electron.app/Contents/Resources" else "resources";
in
stdenv.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  strictDeps = true;

  pname = "sable-desktop";
  inherit (sable-next-unwrapped)
    version
    src
    pnpmDeps
    cargoDeps
    ;

  nativeBuildInputs = [
    makeBinaryWrapper
    nodejs-slim
    pkg-config
    pnpm_12
    pnpmConfigHook
    rustPlatform.cargoSetupHook
    cargo
    rustc
  ]
  ++ lib.optionals isLinux [
    autoPatchelfHook
    rustPlatform.bindgenHook
  ]
  ++ lib.optionals isDarwin [ darwin.sigtool ];

  buildInputs = [
    aws-lc
    sqlcipher
  ]
  ++ lib.optionals isLinux [
    libpulseaudio
    openssl
    pipewire
  ];

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    SABLE_BUILD_FLAVOR = "stable";
    VERSION = finalAttrs.version;
  };

  postPatch = ''
    # store paths in the autostart entry break after an update and garbage collection
    substituteInPlace electron/src/linux-schemes.ts \
      --replace-fail "process.execPath, resolve(app.getAppPath())" "'sable'"

    # only runs on darwin, where sigtool's codesign has no --deep
    substituteInPlace electron/after-pack.mjs --replace-fail "'--deep', " ""
  '';

  buildPhase = ''
    runHook preBuild

    cp -r --no-preserve=mode ${sable-next-unwrapped} dist
    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist
    # after-pack.mjs signs the darwin bundle, so edit its resources first
    rm electron-dist/${resourcesDir}/default_app.asar
    echo nix > electron-dist/${resourcesDir}/package-type
    pnpm --dir electron package --dir \
      -c.electronDist="$PWD/electron-dist" \
      -c.electronVersion=${electron.version} \
      -c.extraMetadata.autoUpdate=false

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString isDarwin ''
    mkdir -p $out/Applications
    mv electron/release/mac*/Sable.app $out/Applications
    makeBinaryWrapper $out/Applications/Sable.app/Contents/MacOS/Sable $out/bin/sable
  ''
  + lib.optionalString isLinux ''
    mkdir $out
    cp -r electron/release/linux*-unpacked/share $out
    cp -r electron/release/linux*-unpacked/resources $out/share/sable
    rm $out/share/sable/app-update.yml

    makeBinaryWrapper ${lib.getExe electron} $out/bin/sable \
      --add-flags $out/share/sable/app.asar \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1
  ''
  + ''
    runHook postInstall
  '';

  # stripping breaks the bundle signature
  dontStrip = isDarwin;

  meta = {
    description = "Matrix desktop client with a Rust core and a Svelte interface";
    inherit (sable-next-unwrapped.meta) homepage changelog license;
    maintainers = with lib.maintainers; [
      bartoostveen
      fugi
      lashakamadadze
      matthiasbeyer
      toasteruwu
    ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      # venmic on linux and the bundled Electron on darwin are prebuilt
      binaryNativeCode
    ];
    mainProgram = "sable";
    mainDarwinApp = "Sable.app";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
