{
  lib,
  stdenv,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cmake,
  makeWrapper,
  boost188,
  xz,
  libiconv,
  mold,
  withGog ? false,
  unar ? null,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "innoextract";
  version = "1.9-unstable-2025-02-06";

  src = fetchFromGitHub {
    owner = "dscharrer";
    repo = "innoextract";
    rev = "6e9e34ed0876014fdb46e684103ef8c3605e382e";
    hash = "sha256-bgACPDo1phjIiwi336JEB1UAJKyL2NmCVOhyZxBFLJo=";
  };

  buildInputs = [
    xz
    # pin to oplder boost188 as boost189
    # fails to find cmake bits: https://github.com/dscharrer/innoextract/pull/199
    boost188
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ libiconv ];

  # Python is reported as missing during the build, however
  # including Python does not change the output.

  nativeBuildInputs = [
    cmake
    makeWrapper
    mold
  ];

  cmakeFlags = [ (lib.cmakeFeature "USE_LD" "mold") ];

  strictDeps = true;

  # we need unar to for multi-archive extraction
  postFixup = lib.optionalString withGog ''
    wrapProgram $out/bin/innoextract \
      --prefix PATH : ${lib.makeBinPath [ unar ]}
  '';

  # use unstable as latest release does not yet support cmake-4
  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Tool to unpack installers created by Inno Setup";
    homepage = "https://constexpr.org/innoextract/";
    license = lib.licenses.zlib;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    mainProgram = "innoextract";
  };
}
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  boost,
  cmake,
  nix-update-script,
  unar,
  versionCheckHook,
  xz,
  withGog ? !stdenv.hostPlatform.isStatic,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "innoextract";
  version = "1.13.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "crazy-max";
    repo = "innoextract";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5o+91k4ltjN7aFhdn/JL/bwEg20PZZsgTJqqRK91oWE=";
  };

  postPatch = ''
    substituteInPlace VERSION \
      --replace-fail "innoextract dev" "innoextract ${finalAttrs.version}"
  ''
  + lib.optionalString withGog ''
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
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to unpack installers created by Inno Setup";
    homepage = "https://github.com/crazy-max/innoextract";
    changelog = "https://github.com/crazy-max/innoextract/blob/${finalAttrs.src.tag}/CHANGELOG";
    license = lib.licenses.zlib;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.unix;
    mainProgram = "innoextract";
  };
})
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  cmake,
  makeWrapper,
  boost188,
  xz,
  libiconv,
  mold,
  withGog ? false,
  unar ? null,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "innoextract";
  version = "1.9-unstable-2025-02-06";

  src = fetchFromGitHub {
    owner = "dscharrer";
    repo = "innoextract";
    rev = "6e9e34ed0876014fdb46e684103ef8c3605e382e";
    hash = "sha256-bgACPDo1phjIiwi336JEB1UAJKyL2NmCVOhyZxBFLJo=";
  };

  buildInputs = [
    xz
    # pin to oplder boost188 as boost189
    # fails to find cmake bits: https://github.com/dscharrer/innoextract/pull/199
    boost188
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ libiconv ];

  # Python is reported as missing during the build, however
  # including Python does not change the output.

  nativeBuildInputs = [
    cmake
    makeWrapper
    mold
  ];

  cmakeFlags = [ (lib.cmakeFeature "USE_LD" "mold") ];

  strictDeps = true;

  # we need unar to for multi-archive extraction
  postFixup = lib.optionalString withGog ''
    wrapProgram $out/bin/innoextract \
      --prefix PATH : ${lib.makeBinPath [ unar ]}
  '';

  # use unstable as latest release does not yet support cmake-4
  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Tool to unpack installers created by Inno Setup";
    homepage = "https://constexpr.org/innoextract/";
    license = lib.licenses.zlib;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    mainProgram = "innoextract";
  };
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
