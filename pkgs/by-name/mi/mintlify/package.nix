{
  lib,
  stdenv,
  buildNpmPackage,
  fetchurl,
  nodejs,
  autoPatchelfHook,
  pkg-config,
  libsecret,
  clang_20,
  versionCheckHook,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "mintlify";
  version = "4.3.203";
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://registry.npmjs.org/mint/-/mint-${finalAttrs.version}.tgz";
    hash = "sha256-b3+1UYofJAUO5mfNYpsGSsXr4WOGE6NcEU0870kyPMc=";
  };

  # Upstream is not open source and the npm tarball lacks a lockfile;
  # package-lock.json is generated via `nix-update --generate-lockfile`.
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-9cMZWJIFlx+DtxY9H0iw55uoJAzqzsrchU09nl2xUGE=";

  dontNpmBuild = true;

  nativeBuildInputs =
    lib.optionals stdenv.hostPlatform.isLinux [
      autoPatchelfHook
      pkg-config
    ]
    # keytar bundles an old node-addon-api that fails to compile on Clang >= 21
    ++ lib.optionals stdenv.hostPlatform.isDarwin [ clang_20 ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    libsecret
    (lib.getLib stdenv.cc.cc)
  ];

  # node-gyp leaves Makefiles and object files referencing Python and build headers.
  # Prune intermediate files to keep only the runtime keytar.node addon.
  postInstall = ''
    find $out/lib/node_modules/mint/node_modules/keytar/build -mindepth 1 \
      ! -path '*/build/Release' ! -path '*/build/Release/keytar.node' -delete
  '';

  # Ensure python or build caches do not leak back into the runtime closure on updates
  disallowedRequisites = [
    finalAttrs.npmDeps
    nodejs.python
  ];

  makeWrapperArgs = [
    # mint spawns worker processes by calling `node` directly from PATH
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ nodejs ])
    # Disable background `npm install -g` updates in the read-only store
    "--set"
    "MINTLIFY_DISABLE_AUTOUPDATE"
    "1"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  # Verify that native modules (keytar built from source, @parcel/watcher prebuilt) load correctly
  installCheckPhase = ''
    runHook preInstallCheck
    pushd $out/lib/node_modules/mint
    ${lib.getExe nodejs} -e "require('keytar'); require('@parcel/watcher')"
    popd
    runHook postInstallCheck
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--generate-lockfile" ];
  };

  meta = {
    description = "Command-line tool for previewing, validating and deploying documentation sites";
    homepage = "https://mintlify.com";
    license = with lib.licenses; [
      elastic20
      asl20
      lgpl3Plus
    ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource # keytar compiled from C++ source via node-gyp
      binaryBytecode # minified JavaScript bundle
      binaryNativeCode # prebuilt binaries (@parcel/watcher, sharp, esbuild)
    ];
    maintainers = with lib.maintainers; [ trosler-helsing ];
    mainProgram = "mint";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
