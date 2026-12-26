{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  flatbuffers,
  gettext,
  pkg-config,
  libdigidocpp,
  opensc,
  openldap,
  openssl,
  pcsclite,
  qt6,
  wrapGAppsHook3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qdigidoc";
  version = "4.11.2";

  src = fetchFromGitHub {
    owner = "open-eid";
    repo = "DigiDoc4-Client";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T/AjKYxh7vQbLTH9uLWbf1iUMSRcnDEROgp4RGlgQBQ=";
    fetchSubmodules = true;
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    gettext
    pkg-config
    qt6.qttools
    qt6.wrapQtAppsHook
    # workaround for https://github.com/NixOS/nixpkgs/issues/149812
    wrapGAppsHook3
  ];

  buildInputs = [
    flatbuffers
    libdigidocpp
    opensc
    openldap
    openssl
    pcsclite
    qt6.qtbase
    qt6.qtsvg
  ];

  # qdigidoc needs a (somewhat recent) config, as well as a TSL list for signing to work.
  # To refresh, re-fetch and update what's in the vendor/ directory.
  # Otherwise it tries to download it during the build, which won't work.
  # Also see https://github.com/open-eid/DigiDoc4-Client/wiki/DeveloperTips
  #
  # Sources (and vendored as they change over time):
  #  - https://ec.europa.eu/tools/lotl/eu-lotl.xml
  #  - https://sr.riik.ee/tsl/estonian-tsl.xml
  #  - https://id.eesti.ee/config.{json,ecc.ecpub}
  postUnpack = ''
    cp ${./vendor/eu-lotl.xml} source/client/eu-lotl.xml
    cp ${./vendor/estonian-tsl.xml} source/client/EE.xml
    cp ${./vendor/config.json} source/common/config.json
    cp ${./vendor/config.ecc} source/common/config.ecc
    cp ${./vendor/config.ecpub} source/common/config.ecpub
  '';

  # qdigidoc4's `QPKCS11::reload()` dlopen()s "opensc-pkcs11.so" in QLibrary,
  # i.e. OpenSC's module is searched for in libQt5Core's DT_RUNPATH and fixing
  # qdigidoc4's DT_RUNPATH has no effect on Linux (at least OpenBSD's ld.so(1)
  # searches the program's runtime path as well).
  # LD_LIBRARY_PATH takes precedence for all calling objects, see dlopen(3).
  # https://github.com/open-eid/cmake/pull/35 might be an alternative.
  qtWrapperArgs = [
    "--prefix"
    "LD_LIBRARY_PATH"
    ":"
    "${opensc}/lib/pkcs11/"
  ];

  meta = {
    description = "Qt-based UI for signing and verifying DigiDoc documents";
    mainProgram = "qdigidoc4";
    homepage = "https://www.id.ee/";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      flokli
      mmahut
    ];
  };
})
