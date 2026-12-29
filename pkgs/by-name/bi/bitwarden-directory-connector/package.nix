{
  lib,
  buildNpmPackage,
  cargo,
  copyDesktopItems,
  darwin,
  electron,
  fetchFromGitHub,
  makeDesktopItem,
  nix-update-script,
  nixosTests,
  nodejs-slim_26,
  rustc,
  rustPlatform,
  stdenv,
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

  npmFlags = [ "--engine-strict" ];
  npmBuildScript = if cli then "build:cli:prod" else "build:dist";

  # TODO: Builds can't run these macOS tools, remove once @napi-rs/cli >= 3.11.0
  preBuild = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace node_modules/@napi-rs/cli/dist/cli.js \
      --replace-fail /bin/ps ${darwin.ps}/bin/ps \
      --replace-fail /usr/sbin/ioreg ${darwin.IOKitTools}/bin/ioreg \
      --replace-fail /usr/sbin/sysctl ${darwin.system_cmds}/bin/sysctl
  '';

  postBuild = lib.optionalString cli ''
    npm run build:native:release
    npm run copy:native:build-cli
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck

    npm run test

    runHook postCheck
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

        cp -r ${electron.dist} electron-dist
        chmod -R u+w electron-dist

        npm exec electron-builder -- \
          --dir \
          -c.electronDist=electron-dist \
          -c.electronVersion=${electron.version} \
          -c.files='!node_modules/!(dc-native)/**' \
          -c.mac.identity=null \
          -c.npmRebuild=false
      ''
      + lib.optionalString stdenv.hostPlatform.isLinux ''
        mkdir -p $out/share/bitwarden-directory-connector
        cp -r dist/*-unpacked/resources $out/share/bitwarden-directory-connector

        for icon in resources/icons/*.png; do
          install -Dm444 "$icon" \
            "$out/share/icons/hicolor/$(basename "$icon" .png)/apps/bitwarden-directory-connector.png"
        done

        makeWrapper ${lib.getExe electron} $out/bin/bitwarden-directory-connector \
          --add-flags $out/share/bitwarden-directory-connector/resources/app.asar \
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
          --set-default ELECTRON_IS_DEV 0 \
          --inherit-argv0
      ''
      + lib.optionalString stdenv.hostPlatform.isDarwin ''
        mkdir -p $out/Applications
        cp -r dist/mac*/"Bitwarden Directory Connector.app" $out/Applications

        makeWrapper "$out/Applications/Bitwarden Directory Connector.app/Contents/MacOS/Bitwarden Directory Connector" \
          $out/bin/bitwarden-directory-connector
      ''
      + ''

        runHook postInstall
      '';

  desktopItems = lib.optionals (!cli) [
    (makeDesktopItem {
      name = "bitwarden-directory-connector";
      desktopName = "Bitwarden Directory Connector";
      comment = finalAttrs.meta.description;
      exec = "bitwarden-directory-connector";
      icon = "bitwarden-directory-connector";
      categories = [ "Utility" ];
    })
  ];

  doInstallCheck = cli;
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];

  nativeBuildInputs = [
    cargo
    finalAttrs.nodejs.npm
    rustc
    rustPlatform.cargoSetupHook
  ]
  ++ lib.optionals (!cli && stdenv.hostPlatform.isLinux) [
    copyDesktopItems
  ];

  passthru = {
    tests = {
      inherit (nixosTests) bitwarden-directory-connector bitwarden-directory-connector-cli;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Sync users and groups from LDAP, Entra ID, and other directories to Bitwarden";
    homepage = "https://github.com/bitwarden/directory-connector";
    changelog = "https://github.com/bitwarden/directory-connector/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      Silver-Golden
      SuperSandro2000
      anish
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ]
    ++ lib.platforms.darwin;
    mainProgram = finalAttrs.pname;
  }
  // lib.optionalAttrs (!cli) {
    mainDarwinApp = "Bitwarden Directory Connector.app";
  };
})
