{
  lib,
  python3Packages,
  fetchFromGitHub,
  fetchpatch,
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
  version = "3.0.17";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "librelane";
    repo = "librelane";
    tag = finalAttrs.version;
    hash = "sha256-/vJzgyBtaBqN2pfTz7gt+a6eXma09one5wZdN30sa3I=";
  };

  patches = [
    (fetchpatch {
      name = "openroad-26Q4.patch";
      url = "https://github.com/librelane/librelane/commit/750a6cf15bfc.patch";
      excludes = [
        ".github/*"
        ".gitignore"
        "Changelog.md"
        "flake.nix"
        "nix/*"
        "pyproject.toml"
        "test/*"
        # only cosmetic changes, and does not apply
        "librelane/scripts/odbpy/power_utils.py"
      ];
      hash = "sha256-8yb6d9z+zULEAGKG336vfaecQilFrBddSnp6ttHDjk8=";
    })
  ];

  build-system = [
    python3Packages.poetry-core
  ];

  nativeBuildInputs = [
    makeWrapper
  ];

  pythonRelaxDeps = [
    "click"
    "rapidfuzz"
    # librelane pins cloup<4; every name it imports from cloup still exists in
    # cloup 4.0.0.
    "cloup"
    # librelane pins ciel<3; only Family.by_name/get_ciel_home/fetch()
    # (unchanged in ciel 3.0.0) are used, so the pin is safe to relax.
    "ciel"
    # yamlcore 0.1 only makes libyaml optional; CCoreLoader is unchanged.
    "yamlcore"
    # lln-libparse versions follow yosys; the Python API is unchanged.
    "lln-libparse"
    # librelane pins deprecated<2; deprecated.sphinx.deprecated still takes the same arguments.
    "deprecated"
  ];

  dependencies = with python3Packages; [
    click
    cloup
    deprecated
    httpx
    lln-libparse
    lxml
    numpy
    pandas
    pdk-ciel
    psutil
    python3Packages.klayout
    pyyaml
    rapidfuzz
    rich
    semver
    tkinter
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
