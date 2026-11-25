{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  stdenv,
  alsa-lib,
  libpulseaudio,
  udev,
  testers,
  nix-update-script,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "shurectl";
  version = "2.21.0";

  src = fetchFromGitHub {
    owner = "Humblemonk";
    repo = "shurectl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T212yPauq9f+QEcg60EKffARKAMNiTRvD8kvmEcX94Q=";
  };

  cargoHash = "sha256-ShuC4O0VnRT3/Ksp1dCp6tPC13JmSwygpEeL7SlXkgg=";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ pkg-config ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libpulseaudio
    udev
  ];

  # The mock-device integration tests need a feature not enabled in release builds.
  checkFeatures = [ "qa" ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # The test assumes mock writes complete within a fixed wall-clock window.
    "--skip=tests::a_write_pushes_the_next_live_poll_back"
  ];

  # The PTY smoke test uses HOME as the child process's working directory.
  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 62-shure.rules "$out/lib/udev/rules.d/62-shure.rules"
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion { package = finalAttrs.finalPackage; };
  };

  meta = {
    description = "Terminal UI for configuring Shure USB audio interfaces and microphones";
    homepage = "https://github.com/Humblemonk/shurectl";
    changelog = "https://github.com/Humblemonk/shurectl/blob/${finalAttrs.src.tag}/doc/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ jaredmontoya ];
    mainProgram = "shurectl";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
