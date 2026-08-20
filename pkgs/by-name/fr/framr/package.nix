{
  lib,
  stdenv,
  testers,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  installShellFiles,
  nix-update-script,
  dbus,
  wayland,
  libxkbcommon,
  cairo,
  pango,
  libxcursor,
  mesa,
  libgbm,
  libdrm,
  libva-minimal,
  ffmpeg-headless,
  alsa-lib,
  pipewire,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "framr";
  version = "0.18.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "vMohammad24";
    repo = "framr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-B6kr+9DRbQPkqP7KJ+7iMXrNsToV5noTZP5ZzU/34b4=";
  };

  cargoHash = "sha256-7wGe0qGszP8G7OLFFjP3mp8m8p0oB7YNJcPccW53hCI=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    installShellFiles
  ];

  buildInputs = [
    alsa-lib
    cairo
    dbus
    ffmpeg-headless
    libdrm
    libgbm
    libva-minimal
    libxcursor
    libxkbcommon
    mesa
    pango
    pipewire
    wayland
  ];

  postInstall = ''
    install -Dm644 assets/framr-handler.desktop \
      $out/share/applications/framr-handler.desktop
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''

    installShellCompletion --cmd framr \
      --bash <($out/bin/framr completions bash) \
      --zsh <($out/bin/framr completions zsh) \
      --fish <($out/bin/framr completions fish)

    $out/bin/framr man man-pages
    installManPage man-pages/*.1
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    description = "Wayland screenshot, annotation and screen recording tool with ShareX-compatible uploads";
    homepage = "https://github.com/vMohammad24/framr";
    changelog = "https://github.com/vMohammad24/framr/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ vmohammad ];
    mainProgram = "framr";
    platforms = lib.platforms.linux;
  };
})
