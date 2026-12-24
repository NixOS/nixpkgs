{
  lib,
  fetchFromGitHub,
  aws-lc,
  nix-update-script,
  pkg-config,
  pkgsCross,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lazypeon";
  version = "0.1.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Faugus";
    repo = "lazypeon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gD89ehdS1Kij5o4cRSBKb4zC5lRNGKwkd53ztfhMtpI=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ aws-lc ];

  cargoHash = "sha256-p15S9jaiXUjkD+6rjcdF5uc7tFh3d9As9bubQ773sfA=";

  postInstall = ''
    install -Dm644 ${lib.getExe finalAttrs.passthru.gamelogin} -t $out/libexec/openbnet
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  cargoTestFlags = [ "--workspace" ];

  passthru = {
    gamelogin = pkgsCross.mingw-ucrt-x86_64-llvm.rustPlatform.buildRustPackage {
      inherit (finalAttrs) version src cargoDeps;
      __structuredAttrs = true;
      buildAndTestSubdir = "crates/openbnet-gamelogin";
      # avoid needing libunwind.dll
      env.CARGO_TARGET_X86_64_PC_WINDOWS_GNULLVM_RUSTFLAGS = "-C target-feature=+crt-static";
      pname = "openbnet-gamelogin";
      meta = finalAttrs.meta // {
        description = "Windows helper that hands a Battle.net login to a game";
        mainProgram = "openbnet-gamelogin.exe";
        platforms = lib.platforms.windows;
      };
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Command-line Battle.net client built on openbnet";
    homepage = "https://github.com/Faugus/lazypeon";
    changelog = "https://github.com/Faugus/lazypeon/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
    mainProgram = "lazypeon";
  };
})
