{
  lib,
  python3,
  fetchFromGitHub,
  versionCheckHook,
  coreutils,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "getmail6";
  version = "6.22.00";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "getmail6";
    repo = "getmail6";
    tag = "v${finalAttrs.version}";
    hash = "sha256-G2wRyjFEpFhT1OxE76ln5LObnDDNv/Dh35aRYbd+yCQ=";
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
    substituteInPlace getmails \
      --replace-fail 'rcfiles="getmail"' "rcfiles=\"$out/bin/getmail\""

    substituteInPlace test/test_mock_servers.py \
      --replace-fail ' /usr/bin/true' ' ${lib.getExe' coreutils "true"}'
    substituteInPlace test/test_{mark_read,mock_servers,scram}.py \
      --replace-fail ' /bin/true' ' ${lib.getExe' coreutils "true"}'
  '';

  nativeCheckInputs = with python3.pkgs; [
    pytestCheckHook
  ];

  disabledTests = [
    # incompatible with sandbox
    "test_full_imap"
    "test_idle_expunge_abort_imap"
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
