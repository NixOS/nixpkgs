{
  lib,
  buildNpmPackage,
  cargo,
  electron,
  fetchFromGitHub,
  libsecret,
  nix-update-script,
  nixosTests,
  nodejs-slim_26,
  pkg-config,
  python3,
  rustc,
  rustPlatform,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  cli ? false,
}:

buildNpmPackage (finalAttrs: {
  pname = "bitwarden-directory-connector" + lib.optionalString cli "-cli";
  version = "2026.11.0";
  nodejs = nodejs-slim_26;

  src = fetchFromGitHub {
    owner = "bitwarden";
    repo = "directory-connector";
    tag = "v${finalAttrs.version}";
    hash = "sha256-45hQxQHkMPlVa4FkR9USpuL3ShQXcHvuZ3OVo6i9DyA=";
  };

  __structuredAttrs = true;

  postPatch = ''
    substituteInPlace package.json \
      --replace-fail '"preinstall": "npm run sub:init",' "" \
      --replace-fail "cd native && npm install && npm run build:release" "cd native && npm run build:release"

    substituteInPlace electron-builder.json \
      --replace-fail '"afterSign": "scripts/notarize.mjs",' ""

    substituteInPlace webpack.cli.mjs \
      --replace-fail '"source-map"' false
  '';

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-j09yDTZRw+h+NTOeD0wPl+S6fHPc2AnPYmDAwsJSZ64=";

  cargoRoot = "native";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      src
      version
      cargoRoot
      ;
    hash = "sha256-1YcdUuAAIFevZJg4dY9xEBw0TLsUFoMGoMW7ZPKbqjQ=";
  };

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  makeCacheWritable = true;
  npmFlags = [ "--engine-strict" ];
  npmBuildScript = if cli then "build:cli:prod" else "build:dist";

  preBuild = ''
    ln -s ../node_modules native/node_modules
  '';

  postBuild = lib.optionalString cli ''
    npm run build:native:release
    npm run copy:native:build-cli
  '';

  installPhase =
    if cli then
      ''
        runHook preInstall

        mkdir -p $out/libexec/bitwarden-directory-connector
        cp -R build-cli $out/libexec/bitwarden-directory-connector

        makeWrapper ${lib.getExe finalAttrs.nodejs} $out/bin/bitwarden-directory-connector-cli \
          --add-flags $out/libexec/bitwarden-directory-connector/build-cli/bwdc.js

        runHook postInstall
      ''
    else
      ''
        runHook preInstall

        rm -r native/target

        npm exec electron-builder -- \
          --dir \
          -c.electronDist=${electron.dist} \
          -c.electronVersion=${electron.version} \
          -c.files='!node_modules/!(dc-native)/**' \
          -c.npmRebuild=false

        mkdir -p $out/share/bitwarden-directory-connector $out/bin
        cp -r dist/*-unpacked/resources $out/share/bitwarden-directory-connector

        makeWrapper ${lib.getExe electron} $out/bin/bitwarden-directory-connector \
          --add-flags $out/share/bitwarden-directory-connector/resources/app.asar \
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
          --set-default ELECTRON_IS_DEV 0 \
          --inherit-argv0

        runHook postInstall
      '';

  doInstallCheck = cli;
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];

  buildInputs = [
    libsecret
  ];

  nativeBuildInputs = [
    cargo
    finalAttrs.nodejs.npm
    (python3.withPackages (ps: with ps; [ setuptools ]))
    pkg-config
    rustc
    rustPlatform.cargoSetupHook
  ];

  passthru = {
    tests = {
      inherit (nixosTests) bitwarden-directory-connector bitwarden-directory-connector-cli;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "LDAP connector for Bitwarden";
    homepage = "https://github.com/bitwarden/directory-connector";
    changelog = "https://github.com/bitwarden/directory-connector/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      Silver-Golden
      SuperSandro2000
    ];
    platforms = lib.platforms.linux;
    mainProgram = finalAttrs.pname;
  };
})
