{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook4,
  adwaita-icon-theme,
  bashNonInteractive,
  clinfo,
  gtk4,
  libadwaita,
  libdisplay-info,
  libdrm,
  vulkan-tools,
  coreutils,
  systemdMinimal,
  nix-update-script,
  nixosTests,
  hwdata,
  autoAddDriverRunpath,
  versionCheckHook,
  writeShellScript,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lact";
  version = "0.10.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ilya-zlobintsev";
    repo = "LACT";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mxW/20fgPf7mNevztbLpr/y6uvw34LKk3xEfVvSA+oo=";

    postCheckout = ''
      git -C "$out" rev-parse HEAD > "$out/COMMIT"
    '';
  };

  cargoHash = "sha256-vsHSqsqnWwPcRjg+RWfXGHP+DXve8xvKkA6CeHeGIww=";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
    rustPlatform.bindgenHook
    autoAddDriverRunpath
  ];

  buildInputs = [
    gtk4
    libadwaita
    libdisplay-info
    libdrm
  ];

  preBuild = ''
    export VERGEN_GIT_SHA=$(cat COMMIT)
  '';

  checkFlags = [
    # Requires /dev/fuse, which is unavailable in the Nix build sandbox.
    "--skip=tests::apply_settings"
  ];

  # dlopen'd
  env.RUSTFLAGS = "-C link-args=-Wl,--push-state,--no-as-needed,-ldrm,--pop-state";

  postPatch = ''
    substituteInPlace lact-daemon/src/server/handler.rs \
      --replace-fail 'run_command("journalctl",'  'run_command("${systemdMinimal}/bin/journalctl",'

    substituteInPlace lact-daemon/src/server/handler.rs \
      --replace-fail 'Command::new("sh")' 'Command::new("${bashNonInteractive}/bin/bash")'

    substituteInPlace lact-daemon/src/server/handler.rs \
      --replace-fail 'Command::new("clinfo")' 'Command::new("${clinfo}/bin/clinfo")'

    substituteInPlace lact-daemon/src/server/vulkan.rs \
      --replace-fail 'Command::new("vulkaninfo")' 'Command::new("${vulkan-tools}/bin/vulkaninfo")'

    substituteInPlace lact-daemon/src/server/opencl.rs \
      --replace-fail 'Command::new("clinfo")' 'Command::new("${clinfo}/bin/clinfo")'


    substituteInPlace lact-daemon/src/socket.rs \
      --replace-fail 'run_command("chown"' 'run_command("${coreutils}/bin/chown"'

    substituteInPlace res/lactd.service \
      --replace-fail ExecStart={lact,$out/bin/lact}

    # read() looks for the database in /usr/share so we use read_from_file() instead
    substituteInPlace lact-daemon/src/server/handler.rs \
      --replace-fail 'Database::read()' 'Database::read_from_file("${hwdata}/share/hwdata/pci.ids")'
  '';

  postInstall = ''
    make install-resources DESTDIR= PREFIX=$out
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix XDG_DATA_DIRS : "${adwaita-icon-theme}/share"
    )
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgram = writeShellScript "lact-version-check" ''
    "$1" cli --version
  '';

  versionCheckProgramArg = "${placeholder "out"}/bin/lact";

  passthru = {
    tests = { inherit (nixosTests) lact; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Linux GPU configuration and monitoring tool";
    homepage = "https://github.com/ilya-zlobintsev/LACT";
    changelog = "https://github.com/ilya-zlobintsev/LACT/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      atemu
      cything
      johnrtitor
      keenanweaver
    ];
    platforms = lib.platforms.linux;
    mainProgram = "lact";
  };
})
