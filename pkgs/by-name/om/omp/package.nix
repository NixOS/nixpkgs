{
  lib,
  stdenv,
  fetchFromGitHub,
  bun,
  cargo,
  rustc,
  cmake,
  ninja,
  pkg-config,
  rustPlatform,
  autoPatchelfHook,
  installShellFiles,
  makeWrapper,
  libopus,
  alsa-lib,
  libpulseaudio,
  oniguruma,
  pipewire,
  darwin,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  zstd,
  nix-update-script,
  pipewireSupport ? stdenv.hostPlatform.isLinux,
}:
let
  inherit (stdenv.hostPlatform) node;

  addonName = "pi_natives.${node.platform}-${node.arch}.node";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "omp";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "19.4.11";
=======
<<<<<<< HEAD
  version = "19.4.11";
=======
  version = "19.7.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "19.7.0";
=======
  version = "19.4.11";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "can1357";
    repo = "oh-my-pi";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-DURWF6BTd60fxkcN963qKvMK4PL97qTgUAslVUo1dHs=";
=======
<<<<<<< HEAD
    hash = "sha256-DURWF6BTd60fxkcN963qKvMK4PL97qTgUAslVUo1dHs=";
=======
    hash = "sha256-boTTS6Y9ZhNMQYoZVz8BOzJHTlGIkPQz2SFevGBkRFg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-boTTS6Y9ZhNMQYoZVz8BOzJHTlGIkPQz2SFevGBkRFg=";
=======
    hash = "sha256-DURWF6BTd60fxkcN963qKvMK4PL97qTgUAslVUo1dHs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) src;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-xzZgw5xY92NKecE7rbLJ0XNearLzfEnLuPLbkP/Q+CI=";
=======
<<<<<<< HEAD
    hash = "sha256-xzZgw5xY92NKecE7rbLJ0XNearLzfEnLuPLbkP/Q+CI=";
=======
    hash = "sha256-cskKX4hpunw/BJNL3FsUGfKTRclMhqW+CLPzy3/tUVQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-cskKX4hpunw/BJNL3FsUGfKTRclMhqW+CLPzy3/tUVQ=";
=======
    hash = "sha256-xzZgw5xY92NKecE7rbLJ0XNearLzfEnLuPLbkP/Q+CI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace packages/coding-agent/src/cli.ts \
      --replace-fail 'if (Bun.semver.order(Bun.version, MIN_BUN_VERSION) < 0)' 'if (false)'
  ''
  # Cargo 1.102 stabilizes profile.trim-paths.
  + lib.optionalString (lib.versionOlder rustPlatform.rust.rustc.version "1.102") ''
    substituteInPlace .cargo/config.toml \
      --replace-fail 'embed-metadata = false' "" \
      --replace-fail 'checksum-freshness = true' "" \
      --replace-fail 'fingerprint = "content"' "" \
      --replace-fail 'trim-paths = "all"' ""
  ''
  + lib.optionalString (lib.versionOlder rustPlatform.rust.rustc.version "1.101") ''
    substituteInPlace Cargo.toml \
      --replace-fail 'rust-version = "1.101"' 'rust-version = "1.99"'

    substituteInPlace crates/shell/src/bash/vm/proc.rs \
<<<<<<< HEAD
<<<<<<< HEAD
      --replace-fail 'pub const fn has_work(&self)' 'pub fn has_work(&self)'
=======
<<<<<<< HEAD
      --replace-fail 'pub const fn has_work(&self)' 'pub fn has_work(&self)'
=======
      --replace-fail 'pub const fn has_work(&self)' 'pub fn has_work(&self)' \
      --replace-fail 'pub const fn has_code(&self)' 'pub fn has_code(&self)'
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      --replace-fail 'pub const fn has_work(&self)' 'pub fn has_work(&self)' \
      --replace-fail 'pub const fn has_code(&self)' 'pub fn has_code(&self)'
=======
      --replace-fail 'pub const fn has_work(&self)' 'pub fn has_work(&self)'
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    substituteInPlace crates/natives/src/desktop/macos/session.rs \
      --replace-fail \
        'displays_asleep(selector, &online_displays(), CGDisplayIsAsleep)' \
        'displays_asleep(selector, &online_displays(), |id| CGDisplayIsAsleep(id))'
  '';

  # required until https://github.com/NixOS/nixpkgs/issues/255890 & https://github.com/NixOS/nixpkgs/issues/335534 are fixed
  node_modules = stdenv.mkDerivation {
    pname = "${finalAttrs.pname}-node_modules";
    inherit (finalAttrs) version src;

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild

      # ensure node_modules is system agnostic
      bun install \
        --cpu="*" \
        --libc="*" \
        --os="*" \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      find . -type d -name node_modules -exec cp -R --parents {} $out \;

      runHook postInstall
    '';

    # Prevents breaking symlinks in node_modules
    dontFixup = true;

    outputHash = "sha256-aPUsOs+XL4T9HQLUL+XSbh1oh0l7/8YyCCYvZZdS1CU=";
    outputHashMode = "recursive";
  };

  nativeBuildInputs = [
    bun
    cargo
    cmake
    installShellFiles
    makeWrapper
    ninja
    pkg-config
    rustc
    rustPlatform.bindgenHook
    rustPlatform.cargoSetupHook
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ darwin.autoSignDarwinBinariesHook ];

  buildInputs = [
    libopus
    oniguruma
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  appendRunpaths = lib.optionals stdenv.hostPlatform.isLinux (
    [
      "${lib.getLib libpulseaudio}/lib"
      "${lib.getLib alsa-lib}/lib"
    ]
    ++ lib.optionals pipewireSupport [ "${lib.getLib pipewire}/lib" ]
  );

  dontStrip = true;

  env = {
    RUSTC_BOOTSTRAP = "1";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin { BUN_NO_CODESIGN_MACHO_BINARY = "1"; };

  configurePhase = ''
    runHook preConfigure

    cp -R ${finalAttrs.node_modules}/* .

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    echo "Building omp-natives"
    cargo build --release -p omp-natives
    install -Dm755 "target/release/libpi_natives${stdenv.hostPlatform.extensions.sharedLibrary}" \
      "packages/natives/native/${addonName}"
    bun scripts/stamp-native-version.ts \
      "packages/natives/native/${addonName}" \
      --version "${finalAttrs.version}" \
      --no-sign

    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      autoPatchelf -- "packages/natives/native/${addonName}"
    ''}
    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      signIfRequired "packages/natives/native/${addonName}"
    ''}

    echo "Building JS bundle"
    bun --cwd="$PWD/packages/coding-agent" run prepack

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/omp
    cp -R packages python node_modules $out/lib/omp/
    chmod -R u+w $out/lib/omp

    # Prune foreign binaries to eliminate dead code and prevent autoPatchelf issues
    find $out/lib/omp/node_modules -type d \( ${
      lib.concatStringsSep " -o " (
        lib.map (n: "-name '*${n}*'") (
          [
            "musl"
            "sunos"
            "win32"
            "aix"
            "openbsd"
            "freebsd"
          ]
          ++ lib.optionals stdenv.hostPlatform.isDarwin [
            "linux"
            "x64"
          ]
          ++ lib.optionals stdenv.hostPlatform.isLinux [
            "darwin"
          ]
          ++ lib.optionals stdenv.hostPlatform.isx86_64 [
            "arm64"
          ]
        )
      )
    } \) -exec rm -rf {} +
    find $out/lib/omp/node_modules -type f -name '*.exe' -delete

    makeWrapper "${lib.getExe bun}" "$out/bin/omp" --add-flags "$out/lib/omp/packages/coding-agent/dist/cli.js"

    runHook postInstall
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd omp \
      ${lib.concatMapStringsSep " " (sh: "--${sh} <($out/bin/omp completions ${sh})") [
        "bash"
        "zsh"
        "fish"
      ]}
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--subpackage"
      "node_modules"
    ];
  };

  meta = {
    description = "Terminal-based coding agent with multi-model support";
    homepage = "https://omp.sh";
    changelog = "https://github.com/can1357/oh-my-pi/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "omp";
    maintainers = with lib.maintainers; [
      malix
      adamcstephens
    ];
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
