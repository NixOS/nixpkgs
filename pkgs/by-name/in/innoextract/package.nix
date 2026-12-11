{
  lib,
  stdenv,
  fetchFromGitHub,
  boost,
  cmake,
  fetchpatch2,
  unar,
  unstableGitUpdater,
  xz,
  withGog ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "innoextract";
  version = "1.9-unstable-2025-02-06";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "dscharrer";
    repo = "innoextract";
    rev = "6e9e34ed0876014fdb46e684103ef8c3605e382e";
    hash = "sha256-bgACPDo1phjIiwi336JEB1UAJKyL2NmCVOhyZxBFLJo=";
  };

  patches = [
    (fetchpatch2 {
      url = "https://github.com/dscharrer/innoextract/commit/882796e0e9b134b02deeaae4bbfe92920adb6fe2.patch?full_index=1";
      hash = "sha256-lNFRWdslmPaOKAI12bJllb0V2USwsmi3qkpOTENI88g=";
      name = "innoextract-boost-1.89.patch";
    })
  ];

  postPatch = lib.optionalString withGog ''
    substituteInPlace src/cli/gog.cpp \
      --replace-fail 'args.push_back("unar");' 'args.push_back("${lib.getExe' unar "unar"}");' \
      --replace-fail 'args.push_back("lsar");' 'args.push_back("${lib.getExe' unar "lsar"}");'
  '';

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    boost
    xz
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_DECRYPTION" true)
    (lib.cmakeBool "BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "USE_LZMA" true)
    (lib.cmakeBool "STRICT_USE" true)
    (lib.cmakeFeature "USE_LD" "default")
    (lib.cmakeFeature "WITH_CONV" "iconv")
  ];

  doCheck = true;

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Tool to unpack installers created by Inno Setup";
    homepage = "https://constexpr.org/innoextract/";
    changelog = "https://github.com/dscharrer/innoextract/blob/${finalAttrs.src.rev}/CHANGELOG";
    license = lib.licenses.zlib;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    mainProgram = "innoextract";
  };
})
