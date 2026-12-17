{
  lib,
  buildPythonPackage,
  fetchPypi,
  replaceVars,
  opentype-sanitizer,
  meson,
  ninja,
  setuptools,
  setuptools-scm,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "opentype-sanitizer";
  version = "9.2.0";
  pyproject = true;

  src = fetchPypi {
    pname = "opentype_sanitizer";
    inherit (finalAttrs) version;
    hash = "sha256-k7UdARGKA39dQpocNm0F2rrYTCDbFwuiuzNzYcAvZbQ=";
  };

  patches = [
    # Invoke ots-sanitize from the opentype-sanitizer package instead of
    # downloading precompiled binaries from the internet.
    # (nixpkgs-specific, not upstreamable)
    (replaceVars ./0001-use-packaged-ots.patch {
      ots_sanitize = "${opentype-sanitizer}/bin/ots-sanitize";
    })
  ];

  build-system = [
    meson
    ninja
    setuptools
    setuptools-scm
  ];

  pythonImportsCheck = [ "ots" ];

  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    changelog = "https://github.com/googlefonts/ots-python/releases/tag/v${finalAttrs.version}";
    description = "Python wrapper for ots (OpenType Sanitizer)";
    homepage = "https://github.com/googlefonts/ots-python";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ danc86 ];
  };
})
