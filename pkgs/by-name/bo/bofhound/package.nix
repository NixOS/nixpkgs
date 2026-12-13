{
  lib,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "bofhound";
  version = "0.5.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "coffeegist";
    repo = "bofhound";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ry8L8g7b4OjIta8LKLgb68RYlL7uULauCQtO28Zb7bw=";
  };

  pythonRelaxDeps = true;

  pythonRemoveDeps = [ "future" ];

  build-system = with python3Packages; [ poetry-core ];

  dependencies = with python3Packages; [
    adidnsdump
    asn1crypto
    bloodhound
    cffi
    chardet
    click
    cryptography
    dnspython
    flask
    impacket
    itsdangerous
    jinja2
    ldap3
    ldapdomaindump
    markupsafe
    mythic
    pyasn1
    pycparser
    pycryptodomex
    pyopenssl
    requests
    rich
    typer
    websockets
    werkzeug
  ];

  nativeCheckInputs = with python3Packages; [ pytestCheckHook ];

  pythonImportsCheck = [ "bofhound" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Generate BloodHound compatible JSON from logs";
    homepage = "https://github.com/coffeegist/bofhound";
    changelog = "https://github.com/coffeegist/bofhound/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.bsdOriginal;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "bofhound";
  };
})
