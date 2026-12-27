{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  bashNonInteractive,
  testers,
  enableShared ? !stdenv.hostPlatform.isStatic,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gflags";
  version = "2.3.1";

  src = fetchFromGitHub {
    owner = "gflags";
    repo = "gflags";
    tag = "v${finalAttrs.version}";
    hash = "sha256-haLm7T0ZrXLuGMYEszhKkBJEMV9SUjos5X7vXlHd0uU=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = lib.optionals (lib.meta.availableOn stdenv.hostPlatform bashNonInteractive) [
    bashNonInteractive
  ];

  # Upstream forgot to bump the version for 2.3.1
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'set (PACKAGE_VERSION     "2.3.0")' 'set (PACKAGE_VERSION     "${finalAttrs.version}")'
  '';

  # This isn't used by the build and breaks the CMake build on case-insensitive filesystems (e.g., on Darwin)
  preConfigure = "rm BUILD";

  cmakeFlags = [
    (lib.cmakeBool "GFLAGS_BUILD_SHARED_LIBS" enableShared)
    (lib.cmakeBool "GFLAGS_BUILD_STATIC_LIBS" true)
  ];

  doCheck = false;

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests = {
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    cmake-config = testers.hasCmakeConfigModules { package = finalAttrs.finalPackage; };
  };

  meta = {
    description = "C++ library that implements commandline flags processing";
    mainProgram = "gflags_completions.sh";
    longDescription = ''
      The gflags package contains a C++ library that implements commandline flags processing.
      As such it's a replacement for getopt().
      It was owned by Google. google-gflags project has been renamed to gflags and maintained by new community.
    '';
    homepage = "https://gflags.github.io/gflags/";
    changelog = "https://github.com/gflags/gflags/blob/${finalAttrs.src.tag}/ChangeLog.txt";
    license = lib.licenses.bsd3;
    maintainers = [ ];
    platforms = lib.platforms.all;
    pkgConfigModules = [ "gflags" ];
    cmakeConfigModules = [ "gflags" ];
  };
})
