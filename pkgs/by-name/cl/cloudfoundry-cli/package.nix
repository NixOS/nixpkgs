{
  lib,
  callPackage,
  buildGoModule,
  fetchFromGitHub,
  fetchurl,
  installShellFiles,
  runCommand,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "cloudfoundry-cli";
  version = "8.19.1";

  src = fetchFromGitHub {
    owner = "cloudfoundry";
    repo = "cli";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-ovGOHIXfSK9BmJiNAhJXn0ulnG7rVjNdhyeeeneMcH0=";
  };
  vendorHash = "sha256-bVGOhjXxwHS1uNKCA1cJ/jL5mwpF3tDzvf/KYuXICqA=";
  __structuredAttrs = true;

  subPackages = [ "." ];

  # upstream have helpfully moved the bash completion script to a separate
  # repo which receives no releases or even tags
  bashCompletionScript = fetchurl {
    url = "https://raw.githubusercontent.com/cloudfoundry/cli-ci/5f4f0d5d01e89c6333673f0fa96056749e71b3cd/ci/installers/completion/cf8";
    sha256 = "06w26kpnjd3f2wdjhb4pp0kaq2gb9kf87v7pjd9n2g7s7qhdqyhy";
  };

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
    "-X code.cloudfoundry.org/cli/v8/version.binaryBuildDate=1970-01-01"
    "-X code.cloudfoundry.org/cli/v8/version.binaryVersion=${finalAttrs.version}"
    "-X code.cloudfoundry.org/cli/v8/version.binarySHA=${finalAttrs.src.rev}"
  ];

  postInstall = ''
    mv "$out/bin/cli" "$out/bin/cf"
    installShellCompletion --bash $bashCompletionScript
  '';

  doInstallCheck = true;

  versionCheckKeepEnvironment = [ "HOME" ];

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  passthru = {
    withPlugins = callPackage ./with-plugins.nix {
      cloudfoundry-cli = finalAttrs.finalPackage;
    };

    tests.with-plugins =
      runCommand "cloudfoundry-cli-with-plugins-test"
        {
          nativeBuildInputs = [
            (finalAttrs.finalPackage.withPlugins (ps: [ ps.multiapps ]))
            writableTmpDirAsHomeHook
          ];
        }
        ''
          cf plugins | tee plugins.txt
          grep -q '^multiapps' plugins.txt
          cf deploy --help > deploy-help.txt
          grep -q 'Deploy a multi-target app archive' deploy-help.txt
          touch $out
        '';
  };

  meta = {
    description = "Official command line client for Cloud Foundry";
    homepage = "https://github.com/cloudfoundry/cli";
    maintainers = with lib.maintainers; [ ris ];
    mainProgram = "cf";
    license = lib.licenses.asl20;
  };
})
