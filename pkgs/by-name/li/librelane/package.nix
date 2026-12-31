{
  lib,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,

  # nativeBuildInputs
  makeWrapper,

  # dependencies
  pdk-ciel,

  # wrapper runtime dependencies
  abc-verifier,
  klayout,
  magic-vlsi,
  netgen-vlsi,
  openroad,
  ruby,
  verilator,
  yosys,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "librelane";
  version = "3.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "librelane";
    repo = "librelane";
    tag = finalAttrs.version;
    hash = "sha256-2PEFyfqBLEfMWR4Q6tTUUnrqAMmUTbzgAI9WxZyIF84=";
  };

  build-system = [
    python3Packages.poetry-core
  ];

  nativeBuildInputs = [
    makeWrapper
  ];

  pythonRelaxDeps = [
    # librelane pins cloup<4; every name it imports from cloup still exists in
    # cloup 4.0.0.
    "cloup"
    # rapidfuzz 4 keeps the fuzz and process calls librelane uses.
    "rapidfuzz"
    # librelane pins deprecated<2; deprecated.sphinx.deprecated is unchanged.
    "deprecated"
  ];

  dependencies = with python3Packages; [
    click
    cloup
    deprecated
    httpx2
    lln-libparse
    lxml
    minitcl
    numpy
    pandas
    pdk-ciel
    psutil
    python3Packages.klayout
    pyyaml
    rapidfuzz
    rich
    semver
    yamlcore
  ];

  postInstall = ''
    # Create the site-packages subdirectory for librelane
    dest="$out/${python3Packages.python.sitePackages}/librelane"
    mkdir -p "$dest"

    # Copy scripts and examples from the source into the installation
    cp -r librelane/scripts "$dest/"
    cp -r librelane/examples "$dest/"
  '';

  postFixup = ''
    wrapProgram $out/bin/librelane \
      --suffix PYTHONPATH : "$PYTHONPATH" \
      --prefix PATH : ${
        lib.makeBinPath [
          abc-verifier
          klayout
          magic-vlsi
          netgen-vlsi
          openroad
          ruby
          verilator
          yosys
        ]
      }
  '';

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^([0-9.]+)$"
      ];
    };
  };

  meta = {
    description = "ASIC implementation flow infrastructure";
    homepage = "https://github.com/librelane/librelane";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.gonsolo ];
    mainProgram = "librelane";
  };
})
