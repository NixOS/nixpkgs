{
  lib,
  fetchFromGitHub,
  nixosTests,
  openssl,
  python3,
  infcloud ? null,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "radicale";
  version = "3.9.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Kozea";
    repo = "Radicale";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wqnumb/i25CWFYi2LA7YE2phosOzESHzZge7+RAQk84=";
  };

  build-system = with python3.pkgs; [
    setuptools
  ];

  pythonRelaxDeps = [
    "passlib"
  ];

  dependencies =
    with python3.pkgs;
    [
      defusedxml
      passlib
      vobject
      pika
      requests
      ldap3
      python-pam
    ]
    ++ passlib.optional-dependencies.argon2
    ++ passlib.optional-dependencies.bcrypt;

  optional-dependencies = {
    h2 = [ python3.pkgs.hypercorn ];
  };

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    openssl
  ]
  ++ (with python3.pkgs; [
    pytestCheckHook
    waitress
  ]);

  # skip tests which try to measure how long something takes; makes the build fail sometimes
  disabledTests = [ "delay" ];

  # Since 3.5.0 Radicale allows for an optionally bundled InfCloud web client,
  # no need for RadicaleInfcloud.
  postInstall = lib.optionalString (infcloud != null) ''
    ln -s '${infcloud}' $out/${python3.sitePackages}/radicale/web/internal_data/infcloud
  '';

  passthru.tests = {
    inherit (nixosTests) radicale;
  };

  meta = {
    homepage = "https://radicale.org/v3.html";
    changelog = "https://github.com/Kozea/Radicale/releases/tag/${finalAttrs.src.tag}";
    description = "CalDAV and CardDAV server";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      dotlambda
      erictapen
    ];
  };
})
