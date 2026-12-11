{
  lib,
  python3,
  fetchFromGitHub,
  versionCheckHook,
  coreutils,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "getmail6";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "6.21.03";
=======
<<<<<<< HEAD
  version = "6.21.03";
=======
  version = "6.21.04";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "6.21.04";
=======
  version = "6.21.03";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "getmail6";
    repo = "getmail6";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-EmHNJ0dVL11AurXhAAChNqiOvcz4qxG779so4ijuQmk=";
=======
<<<<<<< HEAD
    hash = "sha256-EmHNJ0dVL11AurXhAAChNqiOvcz4qxG779so4ijuQmk=";
=======
    hash = "sha256-UQEbY/lWrf5miHyW3enkBqk39TePzZIClg+NY8ulzAs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-UQEbY/lWrf5miHyW3enkBqk39TePzZIClg+NY8ulzAs=";
=======
    hash = "sha256-EmHNJ0dVL11AurXhAAChNqiOvcz4qxG779so4ijuQmk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = with python3.pkgs; [
    setuptools
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  pythonImportsCheck = [ "getmailcore" ];

  postPatch = ''
    # getmail spends a lot of effort to build an absolute path for
    # documentation installation; too bad it is counterproductive now
    sed -e '/datadir or prefix,/d' -i setup.py
    sed -e 's,/usr/bin/getmail,$(dirname $0)/getmail,' -i getmails

    substituteInPlace test/test_mock_servers.py \
      --replace-fail '/bin/true' '${lib.getExe' coreutils "true"}'
  '';

  nativeCheckInputs = with python3.pkgs; [
    pytestCheckHook
  ];

  disabledTests = [
    # incompatible with sandbox
    "test_full_imap"
    "test_idle_expunge_abort_imap"
    "test_imap_ssl_parameters"
  ];

  meta = {
    description = "Program for retrieving mail";
    homepage = "https://getmail6.org";
    changelog = "https://github.com/getmail6/getmail6/blob/${finalAttrs.src.tag}/docs/CHANGELOG";
    license = lib.licenses.gpl2Plus;
    mainProgram = "getmail";
    maintainers = with lib.maintainers; [
      abbe
      dotlambda
    ];
  };
})
