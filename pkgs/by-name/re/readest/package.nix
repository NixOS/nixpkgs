{
  alsa-lib,
  autoPatchelfHook,
  cargo-tauri,
  cef-binary,
  fetchFromGitHub,
  fetchPnpmDeps,
  gtk3,
  lib,
  libpulseaudio,
  librsvg,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  nix-update-script,
  nodejs,
  openssl,
  pkg-config,
  pnpm_11_latest,
  pnpmConfigHook,
  rustPlatform,
  wrapGAppsHook3,
  xdg-utils,
  xz,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "readest";
  version = "0.12.26";

  src = fetchFromGitHub {
    owner = "readest";
    repo = "readest";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iwV26TF7/TOxIS0eghfxdkILt+DfFD1eMoJbofzZ8Us=";
    fetchSubmodules = true;
  };

  sourceRoot = "${finalAttrs.src.name}/apps/readest-app";

  patches = [
    # Use the installed desktop entry so URI launches go through the Nix wrapper.
    ./use-installed-uri-handlers.patch
  ];

  postUnpack = ''
    # pnpmConfigHook has to write to ../.., as our sourceRoot is set to
    # apps/readest-app
    chmod -R +w .

    # Select upstream's CEF lockfile and matching Tauri/Cargo overrides.
    cp "$sourceRoot/../../Cargo.cef.lock" \
       "$sourceRoot/../../Cargo.lock"

    cp "$sourceRoot/src-tauri/.cargo/cef.toml" \
       "$sourceRoot/src-tauri/.cargo/config.toml"
  '';

  pnpmRoot = "../..";
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname src version;
    pnpm = pnpm_11_latest;
    fetcherVersion = 5;
    hash = "sha256-IKEhkEWNI1jclessSFKxUNmDnGtiLRhntVX9tEzeC2Y=";
  };

  cargoRoot = "../..";
  cargoHash = "sha256-ojlnuxI5XFLRGFU3Y9PRVeMjYo05myeqWrTzpUEZE8M=";

  buildAndTestSubdir = "src-tauri";

  buildFeatures = [ "cef" ];
  buildNoDefaultFeatures = true;

  # Upstream's CEF fork pins older Rust plugin versions.
  # The HTTP and log JS implementations are identical, and the
  # updater's additional install option only affects Windows.
  tauriBuildFlags = [ "--ignore-version-mismatches" ];

  # Skip WebKit/GStreamer setup; preserve the NVIDIA workaround in preFixup.
  # https://github.com/NixOS/nixpkgs/blob/964f593dcb68c9be87ea8b1b2fd5c093c81a3e1c/pkgs/by-name/ca/cargo-tauri/hook.nix#L39-L48
  dontTauriFixup = true;

  postPatch = ''
    # Use nixpkgs' CEF distribution instead of the crate's download cache.
    # The archive metadata check otherwise triggers a separate download.
    substituteInPlace $cargoDepsCopy/source-registry-*/cef-dll-sys-*/build.rs \
      --replace-fail \
        'download_cef::check_archive_json(&package_version, &path.to_string_lossy())?;' \
        ""

    # The frontend is built explicitly in preBuild.
    substituteInPlace src-tauri/tauri.conf.json \
      --replace-fail \
        '"beforeBuildCommand": "pnpm build && pnpm upload-sourcemaps"' \
        '"beforeBuildCommand": ""' \
      --replace-fail '"createUpdaterArtifacts": true' '"createUpdaterArtifacts": false' \
      --replace-fail '"productName": "Readest"' '"productName": "readest"'

    # Do not generate browser source maps; the upstream cleanup step is skipped.
    substituteInPlace next.config.mjs \
      --replace-fail \
        'productionBrowserSourceMaps: exportOutput' \
        'productionBrowserSourceMaps: false'

    substituteInPlace src/services/constants.ts \
      --replace-fail "autoCheckUpdates: true" "autoCheckUpdates: false" \
      --replace-fail "telemetryEnabled: true" "telemetryEnabled: false"
  '';

  nativeBuildInputs = [
    autoPatchelfHook
    cargo-tauri.hook
    nodejs
    pkg-config
    pnpm_11_latest
    pnpmConfigHook
    rustPlatform.bindgenHook
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    gtk3
    librsvg
    openssl
  ];

  runtimeDependencies = [
    # Loaded by Winit's X11 backend
    libx11
    libxcursor
    libxi
    libxkbcommon
    libxrandr
  ];

  env.CEF_PATH = finalAttrs.passthru.cefPath;

  preBuild = ''
    # The Tauri hook enters src-tauri, where discovery finds the Turso plugin.
    export TAURI_FRONTEND_PATH="$PWD"

    # Assert that `cef-dll-sys` and `cef-binary`'s major versions are the same
    cefMajor=$(
      grep -A1 '^name = "cef-dll-sys"$' "$cargoDepsLockfile" |
        sed -nE 's/^version = "([0-9]+)\..*/\1/p'
    )

    if [ "$cefMajor" != "${lib.versions.major cef-binary.version}" ]; then
      echo "readest: Cargo.lock wants CEF major '$cefMajor', but cef-binary is ${cef-binary.version}" >&2
      exit 1
    fi

    # Set up pdf.js assets.
    pnpm setup-vendors

    # Tauri embeds frontendDist during the Rust build.
    pnpm --filter @readest/readest-app build
  '';

  postInstall = ''
    # Pass OAuth callback URLs and opened files to the application.
    # Remove once cargo-tauri includes https://github.com/tauri-apps/tauri/pull/15929.
    substituteInPlace "$out/share/applications/readest.desktop" \
      --replace-fail $'Exec=readest\n' $'Exec=readest %U\n'
  '';

  preFixup = ''
    addAutoPatchelfSearchPath --no-recurse ${finalAttrs.passthru.cefPath}

    gappsWrapperArgs+=(
      # Preserve cargo-tauri.hook's NVIDIA explicit-sync workaround because
      # dontTauriFixup = true disables the hook's entire fixup script.
      --set-default __NV_DISABLE_EXPLICIT_SYNC 1

      # The opener plugin uses xdg-open to launch the browser for OAuth.
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}"

      # CEF dlopens PulseAudio.
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libpulseaudio ]}"
    )
  '';

  passthru = {
    cefPath = cef-binary.overrideAttrs {
      pname = "cef-path";

      postInstall = ''
        find $out -mindepth 1 -delete
        strip ./Release/*.so*
        mv ./Release/* $out/

        find "./Resources/locales" -maxdepth 1 -type f ! -name 'en-US.pak' -delete
        mv ./Resources/* $out/
        mv ./include $out/

        ${xz}/bin/xz -9 -e -c ./CREDITS.html > "$out/CREDITS.html.xz"
      '';
    };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Modern, feature-rich ebook reader";
    homepage = "https://github.com/readest/readest";
    changelog = "https://github.com/readest/readest/releases/tag/v${finalAttrs.version}";
    mainProgram = "readest";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      eljamm
      kasifrasi
    ];
    platforms = cef-binary.meta.platforms;
  };
})
