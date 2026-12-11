{
  lib,
  python3Packages,
  fetchFromGitHub,

  # tests
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "inventree-part-import";
  version = "1.9.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "30350n";
    repo = "inventree-part-import";
    tag = finalAttrs.version;
    hash = "sha256-EzPojJNFTptqxIeGuqbA2ZlcTmj1BI6IUcOeld64apk=";
  };

  # Tests have not been updated to use the new class name
  postPatch = ''
    substituteInPlace tests/test_cli.py \
      --replace-fail "ParameterTemplate" "PartParameterTemplate"
  '';

  build-system = with python3Packages; [
    hatchling
  ];

  dependencies = with python3Packages; [
    beautifulsoup4
    browser-cookie3
    click
    cutie
    error-helper
    fake-useragent
    inventree
    isocodes
    mouser
    platformdirs
    pyyaml
    requests
    requests-oauthlib
    tablib
    thefuzz
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  pytestImportsCheck = [ "inventree_part_import" ];
=======
<<<<<<< HEAD
  pytestImportsCheck = [ "inventree_part_import" ];
=======
  pythonImportsCheck = [ "inventree_part_import" ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pythonImportsCheck = [ "inventree_part_import" ];
=======
  pytestImportsCheck = [ "inventree_part_import" ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ (with python3Packages; [
    pytestCheckHook
  ]);

  disabledTests = [
    # Requires access to inventree server
    "setup_categories"
  ];

  meta = {
    description = "CLI to import parts from suppliers like DigiKey, LCSC, Mouser, etc. to InvenTree";
    mainProgram = "inventree-part-import";
    homepage = "https://github.com/30350n/inventree-part-import";
    changelog = "https://github.com/30350n/inventree-part-import/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      gigahawk
    ];
  };
})
