{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  cmake,
  abseil-cpp,
  gtest,
  lz4,
  protobuf,
  snappy,
  symlinkJoin,
  testers,
  zlib,
  zstd,
}:

let
  # This standard needs to match the version that orc uses, or compilation
  # fails if the C++ standard version is different from the compiler's default.
  # https://github.com/apache/orc/blob/3738b82366ba64cacae450e7e0e1702c66148afe/CMakeLists.txt#L108
  protobuf' = protobuf.override { abseil-cpp = abseil-cpp.override { cxxStandard = "17"; }; };

  orc-format =
    let
      version = "1.1.1";
      name = "orc-format-${version}";
      archiveName = "${name}.tar.gz";
    in
    fetchurl {
      name = archiveName;
      url = "https://www.apache.org/dyn/closer.lua/orc/${name}/${archiveName}?action=download";
      hash = "sha256-WE3+KkIClGF4/Y/H0SOb54BbntRZarIELe5znniAmSs=";
    };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "apache-orc";
  version = "2.3.1";

  src = fetchFromGitHub {
    owner = "apache";
    repo = "orc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5pY81SM7BALjPL0e7Iov2QbMcUDd3lNC/99U9yiDKfQ=";
  };

  patches = [
    # Orc's CMake declarations do not correctly attempt to link in abseil,
    # so we add the relevant library they need. Without these, we get errors
    # like:
    # <store path>/bin/ld: <store path>/lib/libabsl_raw_hash-set.so.2601.0.0:
    # error adding symbols: DSO missing from command line
    ./cmake-link-abseil.patch
  ];

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = [
    gtest
    lz4
    protobuf'
    snappy
    zlib
    zstd
  ];

  strictDeps = true;

  cmakeFlags = [
    (lib.cmakeBool "BUILD_JAVA" false)
    (lib.cmakeBool "STOP_BUILD_ON_WARNING" false)
    (lib.cmakeBool "INSTALL_VENDORED_LIBS" false)
    (lib.cmakeFeature "GTEST_HOME" "${gtest.dev}")
    (lib.cmakeFeature "LZ4_HOME" "${lz4}")
    (lib.cmakeFeature "PROTOBUF_HOME" "${protobuf'.full}") # Configure script expects to find both executables and headers at this path.
    (lib.cmakeFeature "SNAPPY_HOME" "${snappy.dev}")
    (lib.cmakeFeature "ZLIB_HOME" "${zlib.dev}")
    (lib.cmakeFeature "ZSTD_HOME" "${zstd.dev}")
  ]
  ++ lib.optionals (stdenv.hostPlatform != stdenv.buildPlatform) [
    # Fix (RiscV) cross-compilation
    # See https://github.com/apache/orc/issues/2334
    (lib.cmakeFeature "HAS_PRE_1970_EXITCODE" "0")
    (lib.cmakeFeature "HAS_POST_2038_EXITCODE" "0")
    (lib.cmakeFeature "CMAKE_CXX_FLAGS" "-Wno-unused-parameter")
  ];

  env.ORC_FORMAT_URL = orc-format;

  passthru.tests.cmake-config = testers.hasCmakeConfigModules {
    package = finalAttrs.finalPackage;
    cmakeFlags =
      let
        full =
          pkg:
          symlinkJoin {
            inherit (pkg) name;
            paths = pkg.all;
          };
      in
      [
        (lib.cmakeFeature "LZ4_HOME" "${full lz4}")
        (lib.cmakeFeature "PROTOBUF_HOME" "${protobuf'.full}")
        (lib.cmakeFeature "SNAPPY_HOME" "${full snappy}")
        (lib.cmakeFeature "ZLIB_HOME" "${full zlib}")
        (lib.cmakeFeature "ZSTD_HOME" "${full zstd}")
      ];
  };

  __structuredAttrs = true;

  meta = {
    changelog = "https://github.com/apache/orc/releases/tag/v${finalAttrs.version}";
    description = "Smallest, fastest columnar storage for Hadoop workloads";
    homepage = "https://github.com/apache/orc/";
    license = lib.licenses.asl20;
    maintainers = [ ];
    platforms = lib.platforms.all;
    cmakeConfigModules = [ "orc" ];
  };
})
