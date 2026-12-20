{
  lib,
  stdenvNoCC,
  buildPythonPackage,
  fetchFromGitHub,
  installShellFiles,
  pytestCheckHook,
  pytest-cov-stub,
  setuptools,
  setuptools-scm,
  versionCheckHook,
  bashInteractive,
  fish,
  zsh,
  shtab,
  enableAllTests ? false,
}:

buildPythonPackage (finalAttrs: {
  pname = "shtab";
  version = "1.11.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tqdm";
    repo = "shtab";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mbki7g0BuMfrSa107nXuvySbxp1AVhGfWFJSVQe6sYE=";
  };

  nativeBuildInputs = [
    installShellFiles
    setuptools
    setuptools-scm
  ];

  nativeCheckInputs = [
    bashInteractive
    pytestCheckHook
    pytest-cov-stub
    versionCheckHook
  ]
  ++ lib.optionals enableAllTests [
    fish
    zsh
  ];

  pythonImportsCheck = [ "shtab" ];

  postInstall = lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
    installShellCompletion --cmd shtab \
        --bash <("$out/bin/shtab" --print-own-completion bash) \
        --fish <("$out/bin/shtab" --print-own-completion fish) \
        --zsh <("$out/bin/shtab" --print-own-completion zsh)
  '';

  # Keep fish and zsh out of our closure to avoid making them mass rebuilds.
  passthru.tests.full = shtab.override { enableAllTests = true; };

  meta = {
    description = "Automagic shell tab completion for Python CLI applications";
    mainProgram = "shtab";
    homepage = "https://tqdm.github.io/shtab/";
    changelog = "https://github.com/tqdm/shtab/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
