{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  coreutils,
  diffutils,
  gawk,
  makeWrapper,
  gnugrep,
  gnused,
  perl,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "clitest";
  version = "0.5.0";

  src = fetchFromGitHub {
    owner = "aureliojargas";
    repo = "clitest";
    tag = "${finalAttrs.version}";
    hash = "sha256-DdIX9kL1NhHOefJgdLx7DlWfbswAcmvcuNAvAr4z1bg=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ makeWrapper ];

  dontConfigure = true;
  dontBuild = true;

  doCheck = true;
  nativeCheckInputs = [
    perl
    # test/cd.sh runs a bare `cd`, which needs existing $HOME
    writableTmpDirAsHomeHook
  ];
  checkPhase = ''
    runHook preCheck
    # SIGPIPE is ignored in the build sandbox, so commands cut off
    # by `head` print "Broken pipe" to stderr.
    substituteInPlace test.md \
      --replace-fail \
        'test/option-debug-color.sh | head -n 3' \
        'test/option-debug-color.sh 2>/dev/null | head -n 3'
    sh ./clitest --first --progress none test.md
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 clitest -t $out/bin
    wrapProgram $out/bin/clitest \
        --prefix PATH : ${
          lib.makeBinPath [
            coreutils
            diffutils
            gawk
            gnugrep
            gnused
            perl
          ]
        }
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command line tester that runs shell sessions documented in text files";
    homepage = "https://github.com/aureliojargas/clitest";
    changelog = "https://github.com/aureliojargas/clitest/releases/tag/${finalAttrs.version}";
    mainProgram = "clitest";
    license = with lib.licenses; [ mit ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ castorNova2 ];
  };
})
