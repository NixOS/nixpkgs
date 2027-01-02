{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libxkbcommon,
  makeBinaryWrapper,
  installShellFiles,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  wayland,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zensmu";
  version = "0.9.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "brauliobo";
    repo = "zensmu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Tdq2ltWD7RSiB0wgVoHcstx94whEALiaoYTAutUEmGg=";
  };

  cargoHash = "sha256-KxqvPBP0r5ogsbtfmkiSHxMX/KeA0miW3XOm3EQkgLo=";

  nativeBuildInputs = [
    pkg-config
    makeBinaryWrapper
    installShellFiles
  ];

  buildInputs = [
    libxkbcommon
    wayland
  ];

  checkFlags = [
    "--skip=driver::tests::driver_staging_directory_is_private"
    "--skip=driver::tests::temporary_parent_requires_trusted_ancestors_and_fallback"
    "--skip=driver::tests::thin_packaging_hooks_are_consistent_valid_shell_and_delegate_to_zensmu"
  ];

  postInstall = ''
    wrapProgram $out/bin/zensmu-gui \
          --prefix LD_LIBRARY_PATH : "${
            lib.makeLibraryPath [
              libGL
              libx11
              libxcb
              libxcursor
              libxi
              libxkbcommon
              libxrandr
              wayland
            ]
          }"

    install -Dm 644 packaging/desktop/zensmu-gui.desktop $out/share/applications/zensmu-gui.desktop
    install -Dm 644 packaging/desktop/zensmu.svg $out/share/icons/hicolor/scalable/apps/zensmu.svg

    substituteInPlace $out/share/applications/zensmu-gui.desktop \
      --replace-fail "Exec=/usr/bin/zensmu-gui" "Exec=zensmu-gui"

    install -Dm644 "packaging/systemd/zensmu-apply.service" \
      "$out/lib/systemd/system/zensmu-apply.service"
    install -Dm644 "packaging/systemd/zensmu-record.service" \
      "$out/lib/systemd/user/zensmu-record.service"
    install -Dm644 "packaging/systemd/zensmu-exporter.service" \
      "$out/lib/systemd/user/zensmu-exporter.service"
    install -Dm755 "packaging/systemd/zensmu-resume" \
      "$out/lib/systemd/system-sleep/zensmu-resume"

    substituteInPlace "$out/lib/systemd/system/zensmu-apply.service" "$out/lib/systemd/user/zensmu-record.service" \
      "$out/lib/systemd/user/zensmu-exporter.service" "$out/lib/systemd/system-sleep/zensmu-resume" \
      --replace-fail "/usr/bin/zensmu" "$out/bin/zensmu"

    install -Dm644 "packaging/polkit/org.zensmu.policy" \
      "$out/share/polkit-1/actions/org.zensmu.policy"

    substituteInPlace "$out/share/polkit-1/actions/org.zensmu.policy" \
      --replace-fail "/usr/bin/zensmu" "$out/bin/zensmu"
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd zensmu \
      --bash <($out/bin/zensmu completions bash) \
      --fish <($out/bin/zensmu completions fish) \
      --zsh <($out/bin/zensmu completions zsh)

    installManPage --name zensmu.1 <($out/bin/zensmu manpage)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Safety-first Rust CLI, live TUI, and unprivileged GUI for AMD Ryzen SMU control and telemetry on Linux";
    homepage = "https://github.com/brauliobo/zensmu";
    changelog = "https://github.com/brauliobo/zensmu/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ frai3mega ];
    mainProgram = "zensmu";
    platforms = lib.platforms.linux;
  };
})
