{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  cyclonedds,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cyclonedds-cxx";
  version = "11.1.1";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "eclipse-cyclonedds";
    repo = "cyclonedds-cxx";
    tag = finalAttrs.version;
    hash = "sha256-9A0q1XS33d8q6W8roLKMEuySS+0C/gxZ6umH9v9aJHc=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = [ cyclonedds ];

  meta = {
    description = "C++ binding for Eclipse Cyclone DDS";
    homepage = "https://cyclonedds.io/";
    license = with lib.licenses; [
      epl20
      asl20
    ];
    maintainers = with lib.maintainers; [ linbreux ];
  };
})
