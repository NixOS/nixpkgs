{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  netbox,
  python,
}:

buildPythonPackage (finalAttrs: {
  pname = "netbox-spatial-lens";
  version = "0.7.0";

  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "antoinekh";
    repo = "netbox-spatial-lens";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XKWb1d/2VSo7RYs9TDZuuhVzrOj6AdwcHRptxVWxCio=";
  };

  build-system = [
    setuptools
  ];

  nativeCheckInputs = [
    netbox
  ];

  preFixup = ''
    export PYTHONPATH=${netbox}/opt/netbox/netbox:$PYTHONPATH
  '';

  dontUsePythonImportsCheck = python.pythonVersion != netbox.python.pythonVersion;

  pythonImportsCheck = [
    "netbox_spatial_lens"
  ];

  passthru.pluginName = "netbox_spatial_lens";

  meta = {
    description = "World map, floor plans and rack elevations for NetBox";
    homepage = "https://github.com/antoinekh/netbox-spatial-lens";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ _1000101 ];
    platforms = lib.platforms.linux;
  };
})
