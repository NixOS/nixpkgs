{
  lib,
  buildPythonPackage,
  fetchPypi,

  # build-system
  hatchling,
  hatch-vcs,

  # dependencies
  bokeh,
  packaging,
  panel,
}:

buildPythonPackage (finalAttrs: {
  pname = "panel-material-ui";
  version = "0.17.0";
  pyproject = true;

  src = fetchPypi {
    pname = "panel_material_ui";
    inherit (finalAttrs) version;
    hash = "sha256-jec1Zs472mB3hw3Dk1VzQeF39VpFaTTTXL1rI6kfZ2w=";
  };

  # The sdist already ships the compiled JS bundle; compiling it would
  # require node and panel, which depends on this package
  env.PANEL_MATERIAL_UI_SKIP_COMPILE = "1";

  postPatch = ''
    # panel is only needed at build time to compile the JS bundle
    substituteInPlace pyproject.toml \
      --replace-fail "'panel >=1.10.0', " ""
  '';

  build-system = [
    hatchling
    hatch-vcs
  ];

  # Circular dependency: panel-material-ui is only ever imported through
  # panel, which depends on it
  pythonRemoveDeps = [ "panel" ];

  dependencies = [
    bokeh
    packaging
  ];

  nativeCheckInputs = [
    (panel.override { withMaterialUi = false; })
  ];

  meta = {
    description = "MaterialUI components for Panel";
    homepage = "https://github.com/panel-extensions/panel-material-ui";
    changelog = "https://github.com/panel-extensions/panel-material-ui/blob/main/CHANGELOG.md";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ sarahec ];
  };
})
