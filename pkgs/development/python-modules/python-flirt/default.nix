{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  rustPlatform,
  libiconv,
  pythonAtLeast,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-flirt";
  version = "0.11.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "williballenthin";
    repo = "lancelot";
    rev = "v${finalAttrs.version}";
    hash = "sha256-ximoFRfC7bmAG/nIar1goKKtXFzQAfutpUAfmgWJ9Gk=";
  };

  postPatch = ''
    ln -s ${finalAttrs.cargoDeps.lockFile} Cargo.lock
  '';

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ];

  cargoDeps = rustPlatform.importCargoLock {
    lockFile = ./Cargo.lock;
    outputHashes = {
      "ar-0.9.0" = "sha256-eyi1MlhJVvsiBOsetDHXFpdk+ABeZo/fVXNyvc5mw9s=";
    };
  };

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [ libiconv ];

  buildAndTestSubdir = "pyflirt";

  # PyO3 0.27 supports Python through 3.14
  env = lib.optionalAttrs (pythonAtLeast "3.15") {
    PYO3_USE_ABI3_FORWARD_COMPATIBILITY = "1";
  };

  pythonImportsCheck = [ "flirt" ];

  meta = {
    description = "Python library for parsing, compiling, and matching Fast Library Identification and Recognition Technology (FLIRT) signatures";
    homepage = "https://github.com/williballenthin/lancelot/tree/master/pyflirt";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kaayzouee ];
  };
})
