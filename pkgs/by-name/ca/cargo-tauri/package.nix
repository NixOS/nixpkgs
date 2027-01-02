{
  lib,
  stdenv,
  bzip2,
  callPackage,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  testers,
  xz,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tauri";
  version = "2.13.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tauri-apps";
    repo = "tauri";
    tag = "tauri-cli-v${finalAttrs.version}";
    hash = "sha256-OgAh85bNkWsMDNT6beI7Ko7htviKl8BjucYrot83kqQ=";
  };

  cargoHash = "sha256-4B9Z9TrhONuFwPKVOAk3irb9sE0J5mJ6lpFrHTxucq8=";

  __darwinAllowLocalNetworking = true;

  nativeBuildInputs = lib.optionals (stdenv.hostPlatform.isDarwin || stdenv.hostPlatform.isLinux) [
    pkg-config
  ];

  # Explicitly enable optional `rustls` dependency.
  postPatch = ''
    substituteInPlace crates/tauri/Cargo.toml \
      --replace-fail 'dep:rustls' 'rustls'
  '';

  buildInputs =
    # Required for tauri-macos-sign and RPM support in tauri-bundler
    lib.optionals (stdenv.hostPlatform.isDarwin || stdenv.hostPlatform.isLinux) [
      bzip2
      xz
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      zstd
    ];

  patches = [
    ./skip-icon-macos.patch
    # Linux bundles would download a prebuilt asset:// GStreamer plugin; apps get
    # nixpkgs' build of it through the hook's wrapper instead.
    ./skip-gst-plugin-download.patch
    # https://github.com/tauri-apps/tauri/issues/16805
    ./cargo-1.100.patch
  ];

  cargoBuildFlags = [
    "--package"
    "tauri-cli"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  env = lib.optionalAttrs stdenv.hostPlatform.isLinux {
    ZSTD_SYS_USE_PKG_CONFIG = true;
  };

  passthru = {
    # See ./doc/hooks/tauri.section.md
    hook = callPackage ./hook.nix { cargo-tauri = finalAttrs.finalPackage; };
    gst-plugin = callPackage ./gst-plugin.nix { };

    tests = {
      hook = callPackage ./test-app.nix { cargo-tauri = finalAttrs.finalPackage; };
      version = testers.testVersion { package = finalAttrs.finalPackage; };
    };

    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "tauri-cli-v(.*)"
      ];
    };
  };

  meta = {
    description = "Build smaller, faster, and more secure desktop applications with a web frontend";
    homepage = "https://tauri.app/";
    changelog = "https://github.com/tauri-apps/tauri/releases/tag/tauri-cli-v${finalAttrs.version}";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      getchoo
      happysalada
    ];
    mainProgram = "cargo-tauri";
  };
})
