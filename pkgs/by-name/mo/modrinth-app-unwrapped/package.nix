{
  lib,
  stdenv,
  cacert,
  cargo-tauri,
  desktop-file-utils,
  fetchFromGitHub,
  gradle_9,
  jdk17,
  libseccomp,
  makeBinaryWrapper,
  makeShellWrapper,
  nix-update-script,
  nodejs,
  openssl,
  pkg-config,
  pnpm_12,
  fetchPnpmDeps,
  pnpmConfigHook,
  replaceVars,
  runCommand,
  rustPlatform,
  sqlite,
  turbo,
  webkitgtk_4_1,
  xcbuild,
  zstd,
}:

let
  gradle = gradle_9.override { java = jdk; };
  jdk = jdk17;
  pnpm = pnpm_12;
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "modrinth-app-unwrapped";
  version = "0.24.0";

  src = fetchFromGitHub {
    owner = "modrinth";
    repo = "code";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hvmZNz5n7f9U8aLayWQabMQoe4DH9LAEjxHn1N3spJg=";
  };

  patches = [
    # `packages/app-lib/build.rs` requires a Gradle executable, but our flags
    # are injected through a bash function sourced by the stdenv :(
    #
    # So, re-implement said wrapper to have the same behavior when Gradle is ran in `build.rs`
    (replaceVars ./gradle-from-path.patch {
      # Yes, it has to be a shell wrapper
      # https://github.com/NixOS/nixpkgs/issues/172583
      gradle =
        runCommand "gradle-exe-wrapper-${gradle.version}" { nativeBuildInputs = [ makeShellWrapper ]; }
          ''
            makeShellWrapper ${lib.getExe gradle} $out \
              --add-flags "\''${NIX_GRADLEFLAGS_COMPILE:-}"
          '';
    })

    # `gradle.fetchDeps` doesn't seem to pick up a few integrations here
    # Thankfully that's fine, since it's only for development
    ./remove-spotless.patch

    # The apps sandbox doesn't propagate env vars like `LD_LIBRARY_PATH` by default.
    # They are crucial for Minecraft to find the correct system libraries on NixOS.
    # Tracking Issue: https://github.com/modrinth/code/issues/8540
    # Upstream PR: https://github.com/modrinth/code/pull/8567
    ./passthrough-environment.patch
  ];

  postPatch = ''
    # Let the app know about our actual version number
    substituteInPlace {apps/app,packages/app-lib}/Cargo.toml apps/app-frontend/package.json \
      --replace-fail '1.0.0-local' '${finalAttrs.version}'

    # Ignore running pnpm version not matching the declared version.
    # Pnpm will try to to download the correct version otherwise.
    # See: https://pnpm.io/settings/cli#pmonfail
    echo 'pmOnFail: warn' >> pnpm-workspace.yaml
  '';

  cargoHash = "sha256-hLYEfi4KvrD0G/RdylnuZRa3l/19yTPmdZLphrGhQok=";

  mitmCache = gradle.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  pnpmDeps = fetchPnpmDeps {
    inherit pnpm;
    inherit (finalAttrs) pname version src;
    fetcherVersion = 5;
    hash = "sha256-ji0BhElj/9ZOcg5yhdTMQI0Znoz8O0tgyrAYSXWSKo0=";
  };

  nativeBuildInputs = [
    cacert # Required for turbo
    cargo-tauri.hook
    desktop-file-utils
    gradle
    nodejs
    pkg-config
    pnpm
    pnpmConfigHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    makeBinaryWrapper
    xcbuild
  ];

  buildInputs = [
    openssl
    sqlite
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libseccomp
    webkitgtk_4_1
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ zstd ];

  gradleFlags = [
    "-Dfile.encoding=utf-8"
    "--no-configuration-cache"
  ];

  dontUseGradleBuild = true;
  dontUseGradleCheck = true;

  # Tests fail on other, unrelated packages in the monorepo
  cargoTestFlags = [
    "--package"
    "theseus_gui"
  ];

  # Required for mitmCache
  __darwinAllowLocalNetworking = true;

  env = {
    TURBO_BINARY_PATH = lib.getExe turbo;
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    # Gradle can't connect to its daemon in the sandbox otherwise.
    # See: https://github.com/NixOS/nixpkgs/issues/581487
    JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true";
  };

  # App has multiple gradle projects with different sets of dependencies.
  # Merge them together when updating `deps.json`.
  gradleUpdateScript = ''
    runHook preBuild
    runHook preGradleUpdate

    (cd packages/app-lib/java && gradle nixDownloadDeps)
    (cd packages/modrinth-sandbox/agent && gradle nixDownloadDeps)

    runHook postGradleUpdate
  '';

  # Required for the exe wrapper above
  preBuild = ''
    local nixGradleFlags=()
    concatTo nixGradleFlags gradleFlags gradleFlagsArray
    export NIX_GRADLEFLAGS_COMPILE="''${nixGradleFlags[@]}"

    cp packages/app-lib/.env.prod packages/app-lib/.env
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Pnpm < 12.19 bin shims fail in the darwin sandbox under macOS's /bin/sh.
    # See: https://github.com/pnpm/pnpm/issues/17750
    patchShebangs --build $(find . -type d -path '*/node_modules/.bin')
  '';

  postInstall =
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      makeBinaryWrapper "$out"/Applications/Modrinth\ App.app/Contents/MacOS/Modrinth\ App "$out"/bin/ModrinthApp
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      desktop-file-edit \
        --set-comment "Modrinth's game launcher" \
        --set-key="StartupNotify" --set-value="true" \
        --set-key="Categories" --set-value="Game;ActionGame;AdventureGame;Simulation;" \
        --set-key="Keywords" --set-value="game;minecraft;mc;" \
        --set-key="StartupWMClass" --set-value="ModrinthApp" \
        $out/share/applications/Modrinth\ App.desktop
    '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Modrinth's game launcher";
    longDescription = ''
      A unique, open source launcher that allows you to play your favorite mods,
      and keep them up to date, all in one neat little package
    '';
    homepage = "https://modrinth.com";
    license = with lib.licenses; [
      gpl3Plus
      unfreeRedistributable
    ];
    maintainers = with lib.maintainers; [
      getchoo
      hythera
      encode42
    ];
    mainProgram = "ModrinthApp";
    platforms = with lib.platforms; linux ++ darwin;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # mitm cache
    ];
  };
})
