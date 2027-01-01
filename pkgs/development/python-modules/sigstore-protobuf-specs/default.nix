{
  lib,
  flit-core_3,
  fetchPypi,
  buildPythonPackage,
  betterproto,
  pydantic,
}:

buildPythonPackage (finalAttrs: {
  pname = "sigstore-protobuf-specs";
  version = "0.5.2";
  pyproject = true;

  src = fetchPypi {
    pname = "sigstore_protobuf_specs";
    inherit (finalAttrs) version;
    hash = "sha256-oJYdfjYe38YdCp+ylVcG0T2p3rkoWCpZ2q40sIR3XJM=";
  };

  build-system = [ flit-core_3 ];

  dependencies = [
    betterproto
    pydantic
  ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "sigstore_protobuf_specs" ];

  passthru.skipBulkUpdate = true;

  meta = {
    description = "Library for serializing and deserializing Sigstore messages";
    homepage = "https://github.com/sigstore/protobuf-specs/tree/main/gen/pb-python";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
