{
  # core
  lib,
  fetchFromGitHub,
  fetchurl,
  rustPlatform,
  stdenv,

  # nativeBuildInputs
  cctools,
  gitMinimal,
  zig_0_17,

  # nativeInstallCheckInputs
  versionCheckHook,

  # passthru
  nix-update-script,

  # Install a `tmux` symlink pointing to `vtmux` (conflicts with `pkgs.tmux`).
  tmuxAlias ? false,
}:

let
  # Must match GHOSTTY_VERSION and GHOSTTY_*_SHA256 in
  # third_party/libghostty-rs/libghostty-vt-sys/build.rs.
  ghosttyVersion = "1.1.0";

  ghosttySourceTarball = fetchurl {
    url = "https://release.files.ghostty.org/libghostty-vt/${ghosttyVersion}/libghostty-vt-${ghosttyVersion}.tar.gz";
    hash = "sha256-5rx/Epm1fHTGH7+NigXMECl00KhIcx2uVou3o2Lu5XA=";
  };

  ghosttyDepsTarball = fetchurl {
    url = "https://release.files.ghostty.org/libghostty-vt/${ghosttyVersion}/libghostty-vt-${ghosttyVersion}-deps.tar.gz";
    hash = "sha256-pBZaOtFhk6B0Drd9GxN51Dz9kPQtQqib90ziF5TrWsg=";
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vtmux";
  version = "3.8a-2";

  src = fetchFromGitHub {
    owner = "martintrojer";
    repo = "vtmux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+ROpe4UnAaih0K8iAZ06/LBkQon2hh/4dwQsJ8kAuEE=";
  };

  cargoHash = "sha256-tjAVyJu2tALB4HLz2XfiAJXDzwV6/g0ZTvbiNAkvjEw=";

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    gitMinimal
    zig_0_17
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cctools
  ];

  # Zig's setup hook overrides configure/build/check/install phases; Cargo
  # drives Zig via vtmux-ghostty-vt-sys's build.rs instead.
  dontUseZigConfigure = true;
  dontUseZigBuild = true;
  dontUseZigCheck = true;
  dontUseZigInstall = true;

  cargoBuildFlags = [
    "--package"
    "vtmux"
  ];

  # Run the pure library unit tests in the sandbox; the `vtmux` integration
  # tests, `vtmux-server` PTY/socket tests, and `xtask` oracle/regress suites
  # require a reference tmux 3.8a binary or PTYs.
  cargoTestFlags = [
    "--lib"
    "--package"
    "vtmux-core"
    "--package"
    "vtmux-vt"
    "--package"
    "vtmux-snapshot"
    "--package"
    "vtmux-client"
  ];

  env = {
    GHOSTTY_SOURCE_TARBALL = ghosttySourceTarball;
    GHOSTTY_DEPS_TARBALL = ghosttyDepsTarball;
  };

  postInstall = lib.optionalString tmuxAlias ''
    ln -s vtmux $out/bin/tmux
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-V";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Drop-in tmux 3.8a replacement in Rust on Ghostty's libghostty-vt";
    homepage = "https://github.com/martintrojer/vtmux";
    changelog = "https://github.com/martintrojer/vtmux/releases/tag/${finalAttrs.src.tag}";
    license = [
      lib.licenses.isc
      lib.licenses.mit
    ];
    maintainers = with lib.maintainers; [ martintrojer ];
    mainProgram = "vtmux";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
