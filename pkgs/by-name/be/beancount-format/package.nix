{
  lib,
  fetchFromGitHub,
  rustPlatform,
  python3,
  nix-update-script,
  testers,
  runCommand,
  beancount,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "beancount-format";
  version = "0.2.3";

  src = fetchFromGitHub {
    owner = "trim21";
    repo = "beancount-format";
    tag = "v${finalAttrs.version}";
    hash = "sha256-D2LmlNGCfCf2hvWhqmBopEo+Cv5CWslcPa47SlKraBM=";
  };

  cargoHash = "sha256-2isk5flar7+QQoBmD+7168a/JpUEc1pGft1FP3UzKr4=";

  nativeBuildInputs = [
    python3
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "v([0-9.]+)"
    ];
  };

  doInstallCheck = true;
  postInstallCheck = ''
    $out/bin/beancount-format --help > /dev/null
  '';

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };

    help = runCommand "${finalAttrs.pname}-help-test" { } ''
      ${lib.getExe finalAttrs.finalPackage} --help > /dev/null
      touch $out
    '';

    format =
      # the goal is to make sure that after a formating, the file is still valid beancount "code"
      runCommand "${finalAttrs.pname}-format-test"
        {
          nativeBuildInputs = [ beancount ];
        }
        ''
          cat > ledger.beancount <<'EOF'
          2024-01-01 open Assets:Cash
          2024-01-01 open Expenses:Food

          2024-01-02 * "Coffee"
            Expenses:Food  5.00 EUR
            Assets:Cash
          EOF

          ${lib.getExe finalAttrs.finalPackage} ledger.beancount

          # check the the formated text does not change when formating again
          ${lib.getExe finalAttrs.finalPackage} --exit-code ledger.beancount
          bean-check ledger.beancount

          touch $out
        '';

  };

  __structuredAttrs = true;

  meta = {
    description = "Beancount formater written in rust";
    mainProgram = "beancount-format";
    homepage = "https://github.com/trim21/beancount-format";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ slashformotion ];
  };
})
