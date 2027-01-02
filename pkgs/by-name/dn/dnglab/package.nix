{
  fetchFromGitHub,
  installShellFiles,
  lib,
  libjxl,
  makeWrapper,
  nix-update-script,
  rustPlatform,
  stdenv,
  versionCheckHook,

  withJXL ? true,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dnglab";
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "dnglab";
    repo = "dnglab";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PcVf+rZxyJqY+pNh+BnH/hyLH8fwXACfQnAcaunpJ4c=";
  };

  cargoHash = "sha256-aHf7yOdRTiLcFtyRSvJNrtXbI3S3J6gL0TsAa+nREO0=";

  strictDeps = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  nativeBuildInputs = [
    installShellFiles
  ]
  ++ lib.optional withJXL makeWrapper;

  postFixup = lib.optionalString withJXL ''
    wrapProgram $out/bin/dnglab --set RAWLER_LIBJXL ${lib.getLib libjxl}/lib/libjxl${stdenv.hostPlatform.extensions.sharedLibrary}
  '';

  postInstall = ''
    $out/bin/dnglab-mangen man
    installManPage man/*
    rm -r man/
    installShellCompletion --cmd dnglab \
      --bash <($out/bin/dnglab completions bash) \
      --fish <($out/bin/dnglab completions fish) \
      --zsh <($out/bin/dnglab completions zsh)
    rm $out/bin/{benchmark,identify,dnglab-mangen}
  '';

  checkFlags = [
    # These tests depend on the amount of free space on disk
    "--skip=rawdb::tests::downloads_keep_space_free"
    "--skip=rawdb::tests::write_atomic_removes_part_file_on_error"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=v([\\d.]+)" ];
  };

  meta = {
    description = "Camera RAW to DNG file format converter";
    homepage = "https://github.com/dnglab/dnglab";
    license = lib.licenses.lgpl21Only;
    changelog = "https://github.com/dnglab/dnglab/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [ VlaDexa ];
    mainProgram = "dnglab";
  };
})
