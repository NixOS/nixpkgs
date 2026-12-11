{
  lib,
  fetchFromGitHub,
  buildGoModule,
  installShellFiles,
  stdenv,
  versionCheckHook,
  makeWrapper,

  writableTmpDirAsHomeHook,
  git,
  openssh,
}:

buildGoModule (finalAttrs: {
  pname = "gh";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.106.1";
=======
<<<<<<< HEAD
  version = "2.106.1";
=======
  version = "2.107.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.107.0";
=======
  version = "2.106.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  separateDebugInfo = true;

  src = fetchFromGitHub {
    owner = "cli";
    repo = "cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-gsIFFWOTXwQXoLSCvCgtaXWJ4QeMv4DvlSdrfLsiBk4=";
=======
<<<<<<< HEAD
    hash = "sha256-gsIFFWOTXwQXoLSCvCgtaXWJ4QeMv4DvlSdrfLsiBk4=";
=======
    hash = "sha256-EcO1p3dw49IDQnFzhJdsPd/AWJWcYiwLc1tHefwLgeE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-EcO1p3dw49IDQnFzhJdsPd/AWJWcYiwLc1tHefwLgeE=";
=======
    hash = "sha256-gsIFFWOTXwQXoLSCvCgtaXWJ4QeMv4DvlSdrfLsiBk4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    postCheckout = ''
      git -C "$out" log -1 --pretty=%ct > $out/SOURCE_DATE_EPOCH
    '';
  };

<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-Be3ziofiKo2ZrsM0bpb310DrbQhELDTY+R4qdpbHBUo=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-Be3ziofiKo2ZrsM0bpb310DrbQhELDTY+R4qdpbHBUo=";
=======
  vendorHash = "sha256-D3ENR85VD6Q+3zBOA1M4TCuierFeXBgLmnuuVhRthH4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-D3ENR85VD6Q+3zBOA1M4TCuierFeXBgLmnuuVhRthH4=";
=======
  vendorHash = "sha256-Be3ziofiKo2ZrsM0bpb310DrbQhELDTY+R4qdpbHBUo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  # N.B.: using make (via the generic buildPhase) is intentional.
  buildPhase = null;

  # The custom build script (script/build.go) invoked by make will pick up SOURCE_DATE_EPOCH.
  # It is used as the build date given by gh --version.
  postPatch = ''
    export SOURCE_DATE_EPOCH=$(cat SOURCE_DATE_EPOCH)
  '';

  makeFlags = [
    "bin/gh"
  ]
  ++ lib.optionals (stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
    "manpages"
  ];

  env.GH_VERSION = finalAttrs.version;

  installPhase = ''
    runHook preInstall
    installBin bin/gh
    wrapProgram $out/bin/gh \
      --set-default GH_TELEMETRY false
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installManPage share/man/*/*.[1-9]

    installShellCompletion --cmd gh \
      --bash <($out/bin/gh completion -s bash) \
      --fish <($out/bin/gh completion -s fish) \
      --zsh <($out/bin/gh completion -s zsh)
  ''
  + ''
    runHook postInstall
  '';

  nativeCheckInputs = [
    openssh
    git
    writableTmpDirAsHomeHook
  ];
  doCheck = true;
  __darwinAllowLocalNetworking = finalAttrs.finalPackage.doCheck;
  checkPhase = ''
    runHook preCheck
    go test ./...
    runHook postCheck
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "GitHub CLI tool";
    homepage = "https://cli.github.com/";
    downloadPage = "https://github.com/cli/cli";
    changelog = "https://github.com/cli/cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "gh";
    maintainers = with lib.maintainers; [
      mdaniels5757
      zowoq
      savtrip
    ];
  };
})
