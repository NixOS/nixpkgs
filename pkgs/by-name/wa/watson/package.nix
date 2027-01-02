{
  lib,
  fetchFromGitHub,
  python3,
  installShellFiles,
  fetchpatch,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "watson";
  version = "2.1.0";
  pyproject = true;

  # Python project is called td-watson
  dontCheckPythonMetadata = true;

  src = fetchFromGitHub {
    owner = "jmaupetit";
    repo = "Watson";
    rev = finalAttrs.version;
    sha256 = "sha256-/AASYeMkt18KPJljAjNPRYOpg/T5xuM10LJq4LrFD0g=";
  };

  patches = [
    # https://github.com/jmaupetit/Watson/pull/473
    (fetchpatch {
      name = "fix-completion.patch";
      url = "https://github.com/jmaupetit/Watson/commit/43ad061a981eb401c161266f497e34df891a5038.patch";
      sha256 = "sha256-v8/asP1wooHKjyy9XXB4Rtf6x+qmGDHpRoHEne/ZCxc=";
    })
  ];

  nativeBuildInputs = [ installShellFiles ];

  build-system = with python3.pkgs; [ setuptools ];

  dependencies = with python3.pkgs; [
    arrow
    click
    click-didyoumean
    requests
  ];

  nativeCheckInputs = with python3.pkgs; [
    pytestCheckHook
    pytest-mock
    mock
    pytest-datafiles
  ];

  postInstall = ''
    installShellCompletion --bash --name watson watson.completion
    installShellCompletion --zsh --name _watson watson.zsh-completion
    installShellCompletion --fish watson.fish
  '';

  pythonImportsCheck = [ "watson" ];

  meta = {
    homepage = "https://github.com/jmaupetit/Watson";
    description = "Wonderful CLI to track your time";
    mainProgram = "watson";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      mguentner
      nathyong
    ];
  };
})
