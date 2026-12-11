{
  lib,
  buildGoModule,
  buildNpmPackage,
  fetchFromGitHub,
  nixosTests,
  util-linux,
  versionCheckHook,
}:
buildGoModule (finalAttrs: {
  pname = "alps";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1";
=======
<<<<<<< HEAD
  version = "1";
=======
  version = "1.3.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.3.1";
=======
  version = "1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "migadu";
    repo = "alps";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-uzr0N50qKpIoOr7YFfuhnJ/CTaMvcP7TZujM5YpklMs=";
=======
<<<<<<< HEAD
    hash = "sha256-uzr0N50qKpIoOr7YFfuhnJ/CTaMvcP7TZujM5YpklMs=";
=======
    hash = "sha256-g5ErChOZnwFGFPuSVVjp8feOg7gwljt3Aq5lXPmSSGE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-g5ErChOZnwFGFPuSVVjp8feOg7gwljt3Aq5lXPmSSGE=";
=======
    hash = "sha256-uzr0N50qKpIoOr7YFfuhnJ/CTaMvcP7TZujM5YpklMs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace dist/alps.service \
      --replace-fail /usr/local/bin "$out/bin" \
      --replace-fail /bin/kill "${lib.getExe' util-linux "kill"}"

    rm -r frontend/dist
    cp -r ${finalAttrs.passthru.frontend} frontend/dist
  '';

<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-Nm9TC0j/PSraO1AtxUJmFQWdhdLzeLP0CXY0FZZ6pV8=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-Nm9TC0j/PSraO1AtxUJmFQWdhdLzeLP0CXY0FZZ6pV8=";
=======
  vendorHash = "sha256-vsqTMmk9ErLHa0JoiowOtKDjoGMHV3OJnVEE5FQzaAI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-vsqTMmk9ErLHa0JoiowOtKDjoGMHV3OJnVEE5FQzaAI=";
=======
  vendorHash = "sha256-Nm9TC0j/PSraO1AtxUJmFQWdhdLzeLP0CXY0FZZ6pV8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [ "cmd/alps" ];

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  postInstall = ''
    install -Dm644 -t "$out/lib/systemd/system/" dist/alps.service
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";

  passthru = {
    frontend = buildNpmPackage (finalAttrs': {
      pname = "${finalAttrs.pname}-frontend";
      inherit (finalAttrs) version src;
      sourceRoot = "${finalAttrs'.src.name}/frontend";

<<<<<<< HEAD
<<<<<<< HEAD
      npmDepsHash = "sha256-gR9leLQSPo/qBNf6Yy1b2klawwuhKIvofCSPYkHOJKk=";
=======
<<<<<<< HEAD
      npmDepsHash = "sha256-gR9leLQSPo/qBNf6Yy1b2klawwuhKIvofCSPYkHOJKk=";
=======
      npmDepsHash = "sha256-UybfjBDE0+QKwvLOclGuasSKN9ZOcpmMaCCoGfVw1dw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      npmDepsHash = "sha256-UybfjBDE0+QKwvLOclGuasSKN9ZOcpmMaCCoGfVw1dw=";
=======
      npmDepsHash = "sha256-gR9leLQSPo/qBNf6Yy1b2klawwuhKIvofCSPYkHOJKk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

      postPatch = ''
        rm -r dist
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p "$out"
        cp -r dist/. "$out"

        runHook postInstall
      '';
    });
    tests = { inherit (nixosTests) alps; };
  };

  meta = {
    description = "Simple and extensible webmail";
    homepage = "https://github.com/migadu/alps";
    downloadPage = "https://github.com/migadu/alps/releases";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      booklearner
      madonius
      hmenke
      prince213
    ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "alps";
  };
})
