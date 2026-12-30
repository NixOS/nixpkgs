{
  buildPythonPackage,
  rustPlatform,
  xrcon,
}:

buildPythonPackage {
  pname = "xrcon-rs";
  inherit (xrcon) version src cargoDeps;
  pyproject = true;

  buildAndTestSubdir = "python";

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  # Rust tests run in the xrcon package; there are no Python tests
  doCheck = false;

  pythonImportsCheck = [ "xrcon" ];

  passthru.skipBulkUpdate = true;

  meta = {
    inherit (xrcon.meta) homepage license maintainers;
    description = "Python bindings for xrcon, a Xonotic rcon client";
  };
}
