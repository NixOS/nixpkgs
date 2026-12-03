{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  sphinxHook,
  pallets-sphinx-themes,
  sphinxcontrib-log-cabinet,
  sphinx-tabs,
  myst-parser,

  # large-rebuild downstream dependencies and applications
  flask,
  black,
  magic-wormhole,
  mitmproxy,
  typer,
  flit-core_3,
}:

buildPythonPackage (finalAttrs: {
  pname = "click";
  version = "8.5.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pallets";
    repo = "click";
    tag = finalAttrs.version;
    hash = "sha256-dG59ZMxp+jV0CT10mZaX4p8lWR7WmIn5WyrBkEnIj4I=";
  };

  build-system = [ flit-core_3 ];

  nativeCheckInputs = [ pytestCheckHook ];

  pytestFlags = [
    "-Wignore::pytest.PytestRemovedIn10Warning"
  ];

  disabledTests = [
    # for some reason the tests fail to execute cat, even though they run with less just fine,
    # even adding coreutils to nativeCheckInputs explicitly does not change anything
    "test_echo_via_pager"
    # test fails with filename normalization on zfs
    "test_file_surrogates"
  ];

  # Separate derivation; `myst-parser` indirectly depends on `click`
  passthru.doc = stdenv.mkDerivation {
    inherit (finalAttrs) src meta;
    name = "${finalAttrs.finalPackage.name}-doc";

    nativeBuildInputs = [
      sphinxHook
      pallets-sphinx-themes
      sphinxcontrib-log-cabinet
      sphinx-tabs
      myst-parser
      finalAttrs.finalPackage
    ];

    postInstallSphinx = ''
      mv $out/share/doc/${finalAttrs.finalPackage.name}-doc $out/share/doc/${finalAttrs.finalPackage.name}
    '';
  };

  passthru.tests = {
    inherit
      black
      flask
      magic-wormhole
      mitmproxy
      typer
      ;
  };

  meta = {
    changelog = "https://click.palletsprojects.com/en/stable/changes/#version-${
      lib.replaceStrings [ "." ] [ "-" ] finalAttrs.version
    }";
    homepage = "https://click.palletsprojects.com/";
    description = "Create beautiful command line interfaces in Python";
    longDescription = ''
      A Python package for creating beautiful command line interfaces in a
      composable way, with as little code as necessary.
    '';
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
