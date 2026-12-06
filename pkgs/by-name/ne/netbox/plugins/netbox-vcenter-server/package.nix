{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  wheel,
  pyvmomi,
  netbox,
  python,
}:

buildPythonPackage (finalAttrs: {
  pname = "netbox-vcenter-server";
  version = "0.9.3";

  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sieteunoseis";
    repo = "netbox-vcenter-server";
    rev = "v${finalAttrs.version}";
    hash = "sha256-qOD1jO2t5qrTRzhUjBvPe17JLgfbOHz04S6VGEEGx50=";
  };

  build-system = [
    setuptools
    wheel
  ];

  dependencies = [
    pyvmomi
  ];

  nativeCheckInputs = [
    netbox
  ];

  preFixup = ''
    export PYTHONPATH=${netbox}/opt/netbox/netbox:$PYTHONPATH
  '';

  dontUsePythonImportsCheck = python.pythonVersion != netbox.python.pythonVersion;

  pythonImportsCheck = [
    "netbox_vcenter"
  ];

  passthru.pluginName = "netbox_vcenter";

  meta = {
    description = "NetBox plugin for viewing and importing VMs from VMware vCenter";
    homepage = "https://github.com/sieteunoseis/netbox-vcenter-server";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ _1000101 ];
    platforms = lib.platforms.linux;
  };
})
