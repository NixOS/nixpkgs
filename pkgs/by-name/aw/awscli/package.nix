{
  lib,
  python3Packages,
  fetchFromGitHub,
  cacert,
  groff,
  less,
  versionCheckHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "awscli";
  version = "1.46.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "aws";
    repo = "aws-cli";
    tag = finalAttrs.version;
    hash = "sha256-ztKkviGERrGra/hAq6y/K+MrxfGneA6pHZK55wETyBc=";
  };

  postPatch = ''
    ln -sf ${cacert}/etc/ssl/certs/ca-no-trust-rules-bundle.crt awscli/botocore/cacert.pem
  '';

  pythonRelaxDeps = [
    # botocore must not be relaxed
    "docutils"
    "rsa"
    "python-dateutil"
  ];

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    colorama
    docutils
    jmespath
    python-dateutil
    pyyaml
    rsa
    urllib3

    groff
    less
  ];

  postInstall = ''
    mkdir -p $out/share/bash-completion/completions
    echo "complete -C $out/bin/aws_completer aws" > $out/share/bash-completion/completions/awscli

    mkdir -p $out/share/zsh/site-functions
    mv $out/bin/aws_zsh_completer.sh $out/share/zsh/site-functions

    rm $out/bin/aws.cmd
  '';

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/aws --version | grep -q "${finalAttrs.version}"

    runHook postInstallCheck
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  passthru = {
    inherit (python3Packages) python; # for aws_shell
  };

  meta = {
    homepage = "https://aws.amazon.com/cli/";
    changelog = "https://github.com/aws/aws-cli/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    description = "Unified tool to manage your AWS services";
    license = lib.licenses.asl20;
    mainProgram = "aws";
    maintainers = with lib.maintainers; [ anthonyroussel ];
  };
})
