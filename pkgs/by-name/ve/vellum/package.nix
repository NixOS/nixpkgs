{
  fetchFromGitHub,
  fontconfig,
  installShellFiles,
  lib,
  libgbm,
  libxkbcommon,
  pkg-config,
  rustPlatform,
  versionCheckHook,
  vulkan-loader,
  wayland,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vellum";
  version = "2.0.1";

  src = fetchFromGitHub {
    owner = "greyxp1";
    repo = "vellum";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+deKi8mwmWhDJT0ho7oGWT0yzPqNp2tnTqELrzU91q4=";
  };

  cargoHash = "sha256-LwNQExvee+ZWNb7AKmBFQQJwckF/Eoc0PFmFc73aUZ8=";

  __structuredAttrs = true;

  env.VELLUM_GEN_DIR = "generated";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    fontconfig
    libgbm
    libxkbcommon
    wayland
  ];

  postInstall = ''
    installManPage "$VELLUM_GEN_DIR"/man/*.1 "$VELLUM_GEN_DIR"/man/vellum.5
    installShellCompletion "$VELLUM_GEN_DIR"/completions/vellum.{bash,fish,nu} \
      --zsh "$VELLUM_GEN_DIR"/completions/_vellum
    install -Dm644 "$VELLUM_GEN_DIR"/completions/vellum.elv \
      $out/share/elvish/lib/vellum.elv
    install -Dm644 "$VELLUM_GEN_DIR"/completions/_vellum.ps1 \
      $out/share/powershell/vellum.Completion.ps1
  '';

  postFixup = ''
    # wgpu loads Vulkan dynamically, so its path must be added after RPATH shrinking.
    patchelf --add-rpath "${lib.makeLibraryPath [ vulkan-loader ]}" "$out/bin/vellum"
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Live screen annotation overlay for Wayland";
    homepage = "https://github.com/greyxp1/vellum";
    changelog = "https://github.com/greyxp1/vellum/releases/tag/v${finalAttrs.version}";
    downloadPage = "https://github.com/greyxp1/vellum/releases";
    license =
      with lib.licenses;
      AND [
        isc
        mit
      ];
    maintainers = with lib.maintainers; [
      greyxp1
      poz
    ];
    platforms = lib.platforms.linux;
    mainProgram = "vellum";
  };
})
