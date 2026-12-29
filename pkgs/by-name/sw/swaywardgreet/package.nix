{
  # core functions
  lib,
  fetchFromGitHub,
  rustPlatform,

  # nativeBuildInputs
  installShellFiles,
  pkg-config,
  scdoc,

  # buildInputs
  cairo,
  libGL,
  libxkbcommon,
  pango,
  wayland,

  # nativeCheckInputs
  util-linux,

  # nativeInstallCheckInputs
  versionCheckHook,

  # passthru
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "swaywardgreet";
  version = "26.12.1";

  src = fetchFromGitHub {
    owner = "swayward-wm";
    repo = "swaywardgreet";
    tag = "swaywardgreet-v${finalAttrs.version}";
    hash = "sha256-yIR9RAByMT9Rj9RZ/yrTBhfTwd1sEvrUpAnzezTEePM=";
  };

  cargoHash = "sha256-jKfQXQfeVVZAQuFQyd1xx5Jod58XPVEnx19H7VkUdKU=";

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    installShellFiles
    pkg-config
    scdoc
  ];

  buildInputs = [
    cairo
    libGL
    libxkbcommon
    pango
    wayland
  ];

  nativeCheckInputs = [
    # setsid
    util-linux
  ];

  postInstall = ''
    installShellCompletion --cmd swaywardgreet \
      --bash <($out/bin/swaywardgreet completions bash) \
      --fish <($out/bin/swaywardgreet completions fish) \
      --zsh <($out/bin/swaywardgreet completions zsh)
    scdoc < docs/swaywardgreet.1.scd > swaywardgreet.1
    installManPage swaywardgreet.1
    install -Dm755 contrib/swaywardgreet-session $out/libexec/swaywardgreet-session
    substituteInPlace $out/libexec/swaywardgreet-session \
      --replace-fail 'swaywardgreet "$@"' "$out/bin/swaywardgreet \"\$@\""
    mkdir -p $out/share/doc/swaywardgreet
    cp -r docs examples $out/share/doc/swaywardgreet/
    install -m644 README.md LICENSE $out/share/doc/swaywardgreet/
    for example in examples/config.kdl examples/shared-look.kdl; do
      $out/bin/swaywardgreet validate -c "$example"
    done
  '';

  env.RUSTFLAGS = toString (
    map (arg: "-C link-arg=" + arg) [
      "-Wl,--push-state,--no-as-needed"
      "-lEGL"
      "-lwayland-client"
      "-lwayland-egl"
      "-Wl,--pop-state"
    ]
  );

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-V";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "swaywardgreet-v(.*)"
    ];
  };

  meta = {
    description = "Wayland greetd greeter for the swayward-wm family";
    homepage = "https://github.com/swayward-wm/swaywardgreet";
    changelog = "https://github.com/swayward-wm/swaywardgreet/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ martintrojer ];
    mainProgram = "swaywardgreet";
    platforms = lib.platforms.linux;
  };
})
