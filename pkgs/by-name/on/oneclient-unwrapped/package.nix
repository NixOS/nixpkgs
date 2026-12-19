{
  cacert,
  clangStdenv,
  copyDesktopItems,
  cctools,
  fetchFromGitHub,
  fetchgit,
  fontconfig,
  gn,
  lib,
  libGL,
  linkFarm,
  makeBinaryWrapper,
  makeDesktopItem,
  ninja,
  nix-update-script,
  pkg-config,
  python3,
  rcodesign,
  removeReferencesTo,
  runCommand,
  rustPlatform,
  sqlite,
  stdenv,
  wayland,
  zstd,
}:

let
  # must match [package.metadata] skia of freya-skia-bindings, checked in postPatch
  skiaVersion = "m153-0.101.2";

  infoPlist =
    version:
    lib.generators.toPlist { escape = true; } {
      CFBundleDevelopmentRegion = "en";
      CFBundleDisplayName = "OneClient";
      CFBundleExecutable = "oneclient_app";
      CFBundleIconFile = "icon.icns";
      CFBundleIdentifier = "org.polyfrost.OneClient";
      CFBundleInfoDictionaryVersion = "6.0";
      CFBundleName = "OneClient";
      CFBundlePackageType = "APPL";
      CFBundleShortVersionString = version;
      CFBundleSupportedPlatforms = [ "MacOSX" ];
      CFBundleVersion = version;

      LSEnvironment = {
        ONECLIENT_DISABLE_AUTOUPDATE = "1";
      };

      LSApplicationCategoryType = "public.app-category.games";
      LSMinimumSystemVersion = "10.14";
      NSHighResolutionCapable = true;

      CFBundleURLTypes = [
        {
          CFBundleURLName = "OneClient";
          CFBundleURLSchemes = [ "oneclient" ];
        }
      ];

      NSCameraUsageDescription = "A Minecraft mod is requesting access to your camera.";
      NSMicrophoneUsageDescription = "A Minecraft mod is requesting access to your microphone.";
    };
in
rustPlatform.buildRustPackage.override { stdenv = clangStdenv; } (finalAttrs: {
  pname = "oneclient-unwrapped";
  version = "2.16.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Polyfrost";
    repo = "OneLauncher";
    tag = "oneclient-${finalAttrs.version}";
    hash = "sha256-bPbAHyfYGQ9qA6Mgv5p+MHjZT7yZmW5QJ2c4wS5en2I=";
  };

  cargoHash = "sha256-FjTrX9xJBMrZx+Ybm81Hw0XuIvXzf94ISUJVbdByoCM=";

  env = {
    SKIA_SOURCE_DIR =
      let
        repo = fetchFromGitHub {
          owner = "rust-skia";
          repo = "skia";
          tag = skiaVersion;
          hash = "sha256-xKCkvQoTAMlLvKdVzzSxTST6kER4kRUIDjvTRZ9z72o=";
        };
        # The externals for skia are taken from skia/DEPS
        externals = linkFarm "skia-externals" (
          lib.mapAttrsToList (name: value: {
            inherit name;
            path = fetchgit value;
          }) (lib.importJSON ./skia-externals.json)
        );
      in
      runCommand "source" { } ''
        cp -R ${repo} $out
        chmod -R +w $out
        ln -s ${externals} $out/third_party/externals
      '';

    SKIA_GN_COMMAND = lib.getExe gn;
    SKIA_NINJA_COMMAND = lib.getExe ninja;
  };

  postPatch = ''
    skiaBindings=$(find "$cargoDepsCopy" -path '*/freya-skia-bindings-*/Cargo.toml' -print -quit)
    if [[ -z "$skiaBindings" ]]; then
      echo "freya-skia-bindings not found in the vendored crates, check where skia comes from." >&2
      exit 1
    fi
    skiaWanted=$(awk '/^\[/ { section = $0 } section == "[package.metadata]" && $1 == "skia" { gsub(/"/, "", $3); print $3 }' "$skiaBindings")
    if [[ "$skiaWanted" != ${lib.escapeShellArg skiaVersion} ]]; then
      echo "freya-skia-bindings wants skia $skiaWanted, but SKIA_SOURCE_DIR is ${skiaVersion}." >&2
      echo "Update skiaVersion, its hash and skia-externals.json." >&2
      exit 1
    fi
  '';

  nativeBuildInputs = [
    pkg-config
    python3
    removeReferencesTo
    rustPlatform.bindgenHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cctools.libtool
    makeBinaryWrapper
    rcodesign
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    copyDesktopItems
  ];

  buildInputs = [
    sqlite
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    fontconfig
    libGL
    wayland
  ];

  cargoBuildFlags = [
    "--package"
    "oneclient_app"
    "--package"
    "oneclient_cli"
  ];

  nativeCheckInputs = [ cacert ];

  cargoTestFlags = [
    "--workspace"
    "--exclude"
    "oneclient_core"
  ];

  checkFlags = [
    # downloads the terms of service on first setup
    "--skip=a_cli_on_its_own_runs_headless_and_cleans_up"
  ];

  disallowedReferences = [ finalAttrs.env.SKIA_SOURCE_DIR ];

  postInstall = ''
    # Skia embeds the path to its sources
    remove-references-to -t "$SKIA_SOURCE_DIR" \
      $out/bin/oneclient_app $out/bin/oneclient
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    app="$out/Applications/OneClient.app"
    mkdir -p "$app/Contents/"{MacOS,Resources}

    mv "$out/bin/oneclient_app" "$app/Contents/MacOS/oneclient_app"
    makeBinaryWrapper "$app/Contents/MacOS/oneclient_app" "$out/bin/oneclient_app"

    printf '%s' ${lib.escapeShellArg (infoPlist finalAttrs.version)} > "$app/Contents/Info.plist"
    printf 'APPL????' > "$app/Contents/PkgInfo"

    install -m444 packages/oneclient_app/icons/icon.icns \
      "$app/Contents/Resources/icon.icns"
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    for size in 32x32 64x64 128x128 512x512; do
      install -Dm444 "packages/oneclient_app/icons/$size.png" \
        "$out/share/icons/hicolor/$size/apps/oneclient_app.png"
    done
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    rcodesign sign \
      --code-signature-flags runtime \
      --entitlements-xml-file ${finalAttrs.src}/packages/oneclient_app/distribution/App.entitlements \
      "$out/Applications/OneClient.app"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "oneclient_app";
      desktopName = "OneClient";
      comment = "Next-generation open source Minecraft launcher";
      exec = "oneclient_app";
      icon = "oneclient_app";
      terminal = false;
      startupNotify = true;
      startupWMClass = "oneclient_app";
      categories = [
        "Game"
        "ActionGame"
        "AdventureGame"
        "Simulation"
      ];
      keywords = [
        "mc"
        "minecraft"
        "game"
      ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Next-generation open source Minecraft launcher";
    homepage = "https://polyfrost.org/projects/oneclient";
    changelog = "https://github.com/Polyfrost/OneLauncher/releases/tag/oneclient-${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    mainProgram = "oneclient_app";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [ saadndm ];
  };
})
