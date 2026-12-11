{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  writableTmpDirAsHomeHook,
  viceroy,
}:

buildGoModule (finalAttrs: {
  pname = "fastly";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "17.3.0";
=======
<<<<<<< HEAD
  version = "17.3.0";
=======
  version = "18.0.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "18.0.0";
=======
  version = "17.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "fastly";
    repo = "cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-hJPFqIBvU6TYXFMi9nPhg7xQnBLM1enQ99R/zeFU1HA=";
=======
<<<<<<< HEAD
    hash = "sha256-hJPFqIBvU6TYXFMi9nPhg7xQnBLM1enQ99R/zeFU1HA=";
=======
    hash = "sha256-7Fq/8Zxfc3oLTAMK9/kPGiXadj1IG1GfjyQl0uFdWTM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-7Fq/8Zxfc3oLTAMK9/kPGiXadj1IG1GfjyQl0uFdWTM=";
=======
    hash = "sha256-hJPFqIBvU6TYXFMi9nPhg7xQnBLM1enQ99R/zeFU1HA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    leaveDotGit = true;
    postFetch = ''
      cd "$out"
      git rev-parse --short HEAD > $out/COMMIT
      find "$out" -name .git -print0 | xargs -0 rm -rf
    '';
  };

  subPackages = [ "cmd/fastly" ];

<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-lP9ErGeT+d6T1mS1SpoiMyc/0wbEKBR/Ei55IIK4S68=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-lP9ErGeT+d6T1mS1SpoiMyc/0wbEKBR/Ei55IIK4S68=";
=======
  vendorHash = "sha256-zSThlJRSgj43ljl/nwYl22CigK48aymuKs7Mzrk2sd0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-zSThlJRSgj43ljl/nwYl22CigK48aymuKs7Mzrk2sd0=";
=======
  vendorHash = "sha256-lP9ErGeT+d6T1mS1SpoiMyc/0wbEKBR/Ei55IIK4S68=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
    writableTmpDirAsHomeHook
  ];

  preBuild = ''
    ldflags+=" -X github.com/fastly/cli/pkg/revision.GitCommit=$(cat COMMIT)"
  '';

  ldflags = [
    "-s"
    "-X github.com/fastly/cli/pkg/revision.AppVersion=v${finalAttrs.version}"
    "-X github.com/fastly/cli/pkg/revision.Environment=release"
  ];

  # must embed viceroy to prevent fetching binary release on `fastly compute serve` invocation
  preFixup = ''
    wrapProgram $out/bin/fastly \
      --prefix PATH : ${lib.makeBinPath [ viceroy ]} \
      --set FASTLY_VICEROY_USE_PATH 1
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd fastly \
      --bash <($out/bin/fastly --completion-script-bash) \
      --zsh <($out/bin/fastly --completion-script-zsh)
  '';

  meta = {
    description = "Command line tool for interacting with the Fastly API";
    homepage = "https://github.com/fastly/cli";
    changelog = "https://github.com/fastly/cli/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      ereslibre
      stepbrobd
    ];
    mainProgram = "fastly";
  };
})
