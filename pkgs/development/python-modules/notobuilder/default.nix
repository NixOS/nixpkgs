{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  unstableGitUpdater,
  setuptools,
  setuptools-scm,
  fonttools,
  ufomerge,
  fontmake,
  glyphslib,
  ttfautohint-py,
  ufo2ft,
  gftools,
  fontbakery,
  chevron,
  sh,
  font-v,
  pyyaml,
  ninja,
  writers,
  pyyaml,
  replaceVars,
}:

let
  patchConfig = writers.writePython3Bin "notobuilder-patch-config" {
    libraries = [
      pyyaml
    ];
  } (builtins.readFile ./patchConfig.py);
in
buildPythonPackage {
  pname = "notobuilder";
  version = "0-unstable-2026-12-01";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "notofonts";
    repo = "notobuilder";
    rev = "a6e25634d9bd6b4276929196505145453ba01922";
    hash = "sha256-9qKjE+Y8bn8TjygjihVksRpQLKpRAtrdjQnoiZtNTeQ=";
  };

  patches = [
    ./build-bin.patch
  ];

  postPatch = ''
    substituteInPlace Lib/notobuilder/__main__.py \
      --replace-fail '"ninja"' '"${lib.getExe ninja}"'
  '';

  build-system = [
    setuptools
    setuptools-scm
  ];

  env.SETUPTOOLS_SCM_PRETEND_VERSION = "0.0.0";

  dependencies = [
    fonttools
    ufomerge
    fontmake
    glyphslib
    ttfautohint-py
    ufo2ft
    gftools
    fontbakery
    chevron
    sh
    font-v
    pyyaml
  ]
  ++ gftools.optional-dependencies.qa;

  pythonRelaxDeps = [
    "chevron"
  ];

  pythonImportsCheck = [
    "notobuilder"
    "notoqa"
  ];

  setupHook = replaceVars ./setup-hook.sh {
    patchConfig = lib.getExe patchConfig;
  };

  passthru = {
    inherit patchConfig;
    updateScript = unstableGitUpdater { };
  };

  meta = {
    description = "Python module for building Noto fonts";
    homepage = "https://github.com/notofonts/notobuilder";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jopejoe1 ];
  };
}
