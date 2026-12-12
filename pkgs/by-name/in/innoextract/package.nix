{
  lib,
  stdenv,
  fetchFromGitHub,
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
