{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  alsa-lib,
  dbus,
  openssl,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ratune";
  version = "0.17.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "acmagn";
    repo = "ratune";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vEJyqRPsA3ExbugKpMcOp8+D1TCHfBjzXM+zil6LRDo=";
  };

  cargoHash = "sha256-4PZWG7wdTDXnrOsPHPrOJnAOc6vWm8JkS7z5enfNlTg=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    dbus
    openssl
  ];

  # The player tests use a loopback HTTP server to serve audio fixtures.
  __darwinAllowLocalNetworking = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal music player for Subsonic-compatible servers";
    homepage = "https://github.com/acmagn/ratune";
    changelog = "https://github.com/acmagn/ratune/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ InnocentZero ];
    platforms = with lib.platforms; linux ++ darwin;
    mainProgram = "ratune";
  };
})
