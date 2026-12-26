{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cyclonedds";
  version = "11.1.1";

  src = fetchFromGitHub {
    owner = "eclipse-cyclonedds";
    repo = "cyclonedds";
    tag = finalAttrs.version;
    hash = "sha256-oZdrjAY0JK6xKgoKtZD1z4mrWy0EnFFxJSIpGIpyfYE=";
  };

  nativeBuildInputs = [ cmake ];

  meta = {
    description = "Eclipse Cyclone DDS project";
    homepage = "https://cyclonedds.io/";
    license = lib.licenses.epl20;
    maintainers = with lib.maintainers; [ bachp ];
  };
})
