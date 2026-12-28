{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  fetchNpmDeps,
  npmHooks,
  python3,
  cacert,
  autoPatchelfHook,
  versionCheckHook,
  nodejs_24,
}:

buildNpmPackage.override { nodejs = nodejs_24; } (finalAttrs: {
  pname = "homebridge-config-ui-x";
  version = "5.31.0";

  src = fetchFromGitHub {
    owner = "homebridge";
    repo = "homebridge-config-ui-x";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2Wbi9uyrwolYBTynWR773nADWjHe0UjC1caktJw3S3I=";
  };

  # Deps hash for the root package
  npmDepsHash = "sha256-9CQz332P/q8kzovkEZ6n/n9EX8K9fcdUaLjmnqGFDPA=";

  # Deps src and hash for ui subdirectory
  npmDeps_ui = fetchNpmDeps {
    name = "npm-deps-ui";
    src = "${finalAttrs.src}/ui";
    hash = "sha256-Ut5b7hJD2TkXlu/sUknQlfAJ80wN6O7ytR0Pip7t38c=";
  };

  # Need to also run npm ci in the ui subdirectory
  preBuild = ''
    # Tricky way to run npmConfigHook multiple times
    (
      source ${npmHooks.npmConfigHook}/nix-support/setup-hook
      npmRoot=ui npmDeps=${finalAttrs.npmDeps_ui} makeCacheWritable= npmConfigHook
    )
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    # @angular/build uses sass-embedded, which spawns a prebuilt dart binary
    # linked against an FHS dynamic loader. Patch it so it runs in the sandbox.
    for dir in ui/node_modules/sass-embedded-linux-{x64,arm64}/dart-sass; do
      if [ -d "$dir" ]; then autoPatchelf "$dir"; fi
    done
  ''
  + ''
    # Required to prevent "ng build" from failing due to
    # prompting user for autocompletion
    export CI=true
  '';

  # On darwin, the build failed because openpty() is not declared
  # Uses the prebuild version of @homebridge/node-pty-prebuilt-multiarch instead
  # Remove this (and the makeCacheWritable in preBuild), once we fix
  # compiling node-pty on darwin
  makeCacheWritable = stdenv.hostPlatform.isDarwin;

  npmInstallFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ cacert ];

  # autoPatchelf is only invoked manually in preBuild for sass-embedded; leave
  # the installed output (prebuilt node-pty binaries, etc.) untouched.
  dontAutoPatchelf = true;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Configure Homebridge, monitor and backup from a browser";
    homepage = "https://github.com/homebridge/homebridge-config-ui-x";
    license = lib.licenses.mit;
    mainProgram = "hb-service";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [ fmoda3 ];
    # Works on darwin when not in sandbox because it downloads a prebuilt binary
    # for node-pty at build time, which does not work in sandbox.
    # Need to figure out why this error occurs:
    # ../src/unix/pty.cc:478:13: error: use of undeclared identifier 'openpty'
    # int ret = openpty(&master, &slave, nullptr, NULL, static_cast<winsize*>(&winp));
    broken = stdenv.hostPlatform.isDarwin;
  };
})
