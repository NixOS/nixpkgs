{
  lib,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,
  extras ? [
    "hjson"
    "json5"
    "toml"
    "xml"
    "yaml"
  ],
}:

python3Packages.buildPythonApplication rec {
  pname = "jinja2-cli";
  version = "1.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mattrobenolt";
    repo = "jinja2-cli";
    rev = "v${version}";
    hash = "sha256-hmOWWkMnaf5GF8tVB3qVv/GGG4CgNlOSB2Dy3NFdj8w=";
  };

  build-system = [
    python3Packages.uv-build
  ];

  nativeCheckInputs = [
    python3Packages.pytestCheckHook
  ];

  dependencies =
    with python3Packages;
    [
      jinja2
    ]
    ++ lib.flatten (lib.attrVals extras optional-dependencies);

  pythonImportsCheck = [ "jinja2cli" ];

  optional-dependencies = with python3Packages; {
    hjson = [ hjson ];
    json5 = [ json5 ];
    toml = [ toml ];
    xml = [ xmltodict ];
    yaml = [ pyyaml ];
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI for Jinja2";
    homepage = "https://github.com/mattrobenolt/jinja2-cli";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      jonasfranke
      mattrobenolt
    ];
    mainProgram = "jinja2";
  };
}
