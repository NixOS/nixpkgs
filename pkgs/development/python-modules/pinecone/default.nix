{
  lib,
  buildPythonPackage,
  buildPackages,
  fetchFromGitHub,
  httpx,
  msgspec,
  orjson,
  rustPlatform,
}:

buildPythonPackage rec {
  pname = "pinecone";
  version = "11.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pinecone-io";
    repo = "python-sdk";
    tag = "v${version}";
    hash = "sha256-QnctOBU3GRZHr8Eh4uhodrEa1c9n6lT9+5Fziz29EU8=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-kJHekT2F3jeU/4eb4uIGmHKKiLckEUFJ7ingAms6H9s=";
  };

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ];

  env.PROTOC = "${lib.getExe buildPackages.protobuf}";

  dependencies = [
    httpx
    msgspec
    orjson
  ];

  pythonImportsCheck = [ "pinecone" ];

  meta = {
    description = "Pinecone Python SDK";
    homepage = "https://www.pinecone.io/";
    changelog = "https://github.com/pinecone-io/python-sdk/releases/tag/${src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ happysalada ];
  };
}
