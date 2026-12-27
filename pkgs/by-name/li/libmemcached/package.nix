{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  bison,
  cmake,
  flex,
  cyrus_sasl,
  libevent,
  ctestCheckHook,
  memcached,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libmemcached";
  version = "1.1.4";

  src = fetchFromGitHub {
    owner = "awesomized";
    repo = "libmemcached";
    tag = finalAttrs.version;
    hash = "sha256-jEw6L2/139oo4sGprl9Xp0DTarxAK1bEF2ak2kHWSAs=";
  };

  patches = [
    (fetchpatch {
      name = "libcxx-compat.patch";
      url = "https://github.com/awesomized/libmemcached/commit/547460c12287a34a5993045157a0e13e14203f92.patch";
      includes = [ "test/lib/random.cpp" ];
      hash = "sha256-aH51O4UM3M4yzTtC8bTy+6NKrtPfgqysrvspMZ/gWDc=";
    })
  ];

  nativeBuildInputs = [
    bison
    cmake
    flex
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTING" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "ENABLE_SASL" true)
  ];

  buildInputs = [ libevent ];
  propagatedBuildInputs = [ cyrus_sasl ];

  strictDeps = true;

  doCheck = true;

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    ctestCheckHook
    memcached
  ];

  disabledTests = [
    "bin/memcapable"
    "memcached_regression_lp583031"
  ];

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/awesomized/libmemcached";
    changelog = "https://github.com/awesomized/libmemcached/blob/${finalAttrs.src.tag}/ChangeLog-${lib.versions.majorMinor finalAttrs.version}.md";
    description = "Open source C/C++ client library and tools for the memcached server";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    pkgConfigModules = [ "libmemcached" ];
    cmakeConfigModules = [ "libmemcached" ];
  };
})
