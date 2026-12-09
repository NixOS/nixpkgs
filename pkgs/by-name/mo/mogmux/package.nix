{
  lib,
  stdenv,
  fetchFromGitHub,
  python3Packages,
  installShellFiles,
  git,
  zellij,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mogmux";
  version = "0.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jcpsimmons";
    repo = "mogmux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ANUH8xSED8keygljES5L16MfwrMVpPkGs0KgfictNHY=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  nativeBuildInputs = [
    installShellFiles
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ zellij ])
  ];

  nativeCheckInputs = [
    python3Packages.unittestCheckHook
    git
  ];

  preCheck = ''
    export MOGMUX_STATE_DIR="$(mktemp -d)"
  '';

  unittestFlags = [
    "-s"
    "tests"
  ];

  pythonImportsCheck = [ "mogmux" ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd mog \
      --zsh <($out/bin/mog completion zsh)
  '';

  meta = {
    description = "Configurable multi-agent Zellij workspace with live task titles and floating mission control";
    homepage = "https://github.com/jcpsimmons/mogmux";
    changelog = "https://github.com/jcpsimmons/mogmux/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jcpsimmons ];
    mainProgram = "mog";
    platforms = lib.platforms.unix;
  };
})
