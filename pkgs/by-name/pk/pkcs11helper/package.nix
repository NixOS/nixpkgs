{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  pkg-config,
  openssl,
  autoreconfHook,
}:

stdenv.mkDerivation rec {
  pname = "pkcs11-helper";
  version = "1.31.0";

  src = fetchFromGitHub {
    owner = "OpenSC";
    repo = "pkcs11-helper";
    rev = "${pname}-${version}";
    hash = "sha256-0U3HK/6JmdNwus9fs6g86YrTAFVjgK/o7dQb69A5zlU=";
  };

  patches = [
    # openssl 4 makes ASN1_TIME opaque, so accessor functions are required
    # instead of doing arithmetic on raw structure fields.
    (fetchpatch {
      name = "openssl4-compat.patch";
      url = "https://github.com/OpenSC/pkcs11-helper/commit/59cc22b8d65669da599f1c435fdfe35d4e07db0e.patch";
      excludes = [ "ChangeLog" ];
      hash = "sha256-0iDn3zzF/EoX8iJ220rL20+psdLZK4diqdwsy8p7Oc4=";
    })
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];
  buildInputs = [ openssl ];

  enableParallelBuilding = true;

  meta = {
    homepage = "https://github.com/OpenSC/pkcs11-helper";
    license = with lib.licenses; [
      bsd3
      gpl2Only
    ];
    description = "Library that simplifies the interaction with PKCS#11 providers";
    platforms = lib.platforms.unix;
  };
}
