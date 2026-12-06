{
  lib,
  buildPythonPackage,
  fetchPypi,
  stdenv,
  autoPatchelfHook,
  zlib,
  numpy,
}:

let
  # coacd is published as an abi3 wheel for CPython >= 3.9, one per platform.
  # See https://pypi.org/project/coacd/#files
  sources = {
    x86_64-linux = {
      platform = "manylinux_2_17_x86_64.manylinux2014_x86_64";
      hash = "sha256-bBNbcXrwllI7vr8f2NMm6JUMAkI3/pgGrUbe3YtMMfA=";
    };
    aarch64-linux = {
      platform = "manylinux_2_17_aarch64.manylinux2014_aarch64";
      hash = "sha256-EkKUH8nUnrywNoxo8xyG4ni5pvGiVdEdovFmh5fiYm4=";
    };
  };

  source = sources.${stdenv.hostPlatform.system} or null;
in
buildPythonPackage (finalAttrs: {
  pname = "coacd";
  version = "1.0.14";
  format = "wheel";

  # Upstream ships no wheel outside these two Linux platforms.
  disabled = source == null;

  src =
    if source != null then
      fetchPypi {
        inherit (finalAttrs) pname version;
        format = "wheel";
        dist = "cp39";
        python = "cp39";
        abi = "abi3";
        inherit (source) platform hash;
      }
    else
      null;

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [ zlib ];

  dependencies = [ numpy ];

  pythonImportsCheck = [ "coacd" ];

  meta = {
    description = "Approximate convex decomposition for 3D meshes with collision-aware concavity and tree search";
    homepage = "https://github.com/colin97/CoACD";
    license = lib.licenses.mit;
    mainProgram = "coacd";
    maintainers = [ lib.maintainers.fluffy-den ];
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
