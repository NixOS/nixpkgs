{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  zig_0_16,
  installAgentSkills,
  installShellFiles,
  libnotify,
  makeBinaryWrapper,
  python3Minimal,
  cctools,
  xcbuild,
  versionCheckHook,
  nix-update-script,
  withPython ? true,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "herdr";
  version = "0.9.5";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "herdrdev";
    repo = "herdr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-N7e7oCKxeCoxek6UT8Lweq16rSsQQi34QMb7C2iNpm8=";
  };

  cargoHash = "sha256-a6DgQodo+qa5yg/d+yMfsM9EUv2LQRFrqZgmwgVxggE=";

  zigDeps = zig_0_16.fetchDeps {
    inherit (finalAttrs) pname version;
    src = "${finalAttrs.src}/vendor/libghostty-vt";
    fetchAll = true;
    hash = "sha256-Cy0DdSvce+fhOFIfxHMQGF2b2j16UkS27UpGbfC42XI=";
  };

  nativeBuildInputs = [
    zig_0_16
    installAgentSkills
    installShellFiles
  ]
  ++ lib.optional withPython makeBinaryWrapper
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cctools
    xcbuild
  ];

  postPatch =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      # `ui.toast.delivery = "system"` silently no-ops when notify-send is not on PATH.
      substituteInPlace src/platform/linux.rs \
        --replace-fail 'let mut cmd = command("notify-send");' \
          'let mut cmd = command("${lib.getExe' libnotify "notify-send"}");'

      substituteInPlace vendor/libghostty-vt/src/build/GhosttyLibVt.zig \
        --replace-fail 'lib.bundle_compiler_rt = true;' 'lib.bundle_compiler_rt = false;' \
        --replace-fail 'lib.bundle_ubsan_rt = true;' 'lib.bundle_ubsan_rt = false;'
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      substituteInPlace vendor/libghostty-vt/pkg/apple-sdk/native_link.zig \
        --replace-fail '"/usr/bin/xcrun"' '"xcrun"'

      substituteInPlace vendor/libghostty-vt/src/build/GhosttyLibVt.zig \
        --replace-fail '"/bin/ln"' '"ln"'

      substituteInPlace vendor/libghostty-vt/src/build/LibtoolStep.zig \
        --replace-fail '/bin/cp ' 'cp ' \
        --replace-fail '/usr/bin/ranlib ' 'ranlib '
    '';

  # Upstream binary tests are renamed, added, or changed between releases and
  # depend on host process details, so Nix-only patches for them are brittle.
  doCheck = false;

  dontUseZigBuild = true;
  dontUseZigCheck = true;
  dontUseZigInstall = true;

  postConfigure = ''
    export ZIG_GLOBAL_CACHE_DIR=$(mktemp -d)
    cp -rL ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
    chmod -R u+w "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  postInstall =
    lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd herdr \
        --bash <("$out/bin/herdr" completion bash) \
        --fish <("$out/bin/herdr" completion fish) \
        --zsh <("$out/bin/herdr" completion zsh)
    ''
    # Ship the per-agent hook/plugin sources so integrations can be wired up
    # declaratively (e.g. home-manager) instead of running
    # `herdr integration install <agent>`.
    + ''
      install -d "$out/share/herdr"
      cp -r src/integration/assets "$out/share/herdr/integrations"
      find "$out/share/herdr/integrations" -name '*.test.ts' -delete
    ''
    # The agent integration hooks silently exit when python3 is not on PATH.
    # They are written into $HOME by `herdr integration install`, so a store
    # path substituted into them would dangle after an update and GC; wrap instead.
    # https://github.com/herdrdev/herdr/issues/5348
    + lib.optionalString withPython ''
      wrapProgram "$out/bin/herdr" --suffix PATH : ${lib.makeBinPath [ python3Minimal ]}
    '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--custom-dep"
      "zigDeps"
    ];
  };

  meta = {
    description = "Agent multiplexer that lives in your terminal";
    homepage = "https://herdr.dev";
    changelog = "https://github.com/herdrdev/herdr/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      agilesteel
      faukah
      kevinpita
    ];
    mainProgram = "herdr";
    platforms = lib.platforms.unix;
  };
})
