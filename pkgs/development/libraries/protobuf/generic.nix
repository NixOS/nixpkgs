# The cmake version of this build is meant to enable both cmake and .pc being exported
# this is important because grpc exports a .cmake file which also expects for protobuf
# to have been exported through cmake as well.
{
  lib,
  stdenv,
  abseil-cpp,
  buildPackages,
  cmake,
  fetchFromGitHub,
  fetchpatch,
  gtest,
  zlib,
  version,
  hash,
  versionCheckHook,
  symlinkJoin,

  # downstream dependencies
  python3,
  grpc,
  enableShared ? !stdenv.hostPlatform.isStatic,

  testers,
  protobuf,
  ...
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "protobuf";
  inherit version;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "protocolbuffers";
    repo = "protobuf";
    tag = "v${version}";
    inherit hash;
  };

  outputs = [
    "out"
    "lib"
    "dev"
    "proto"
  ];

  outputChecks = {
    out.disallowedReferences = [
      "dev"
    ];
    lib.disallowedReferences = [
      "out"
      "dev"
    ];
    proto.disallowedReferences = [
      "out"
      "lib"
      "dev"
    ];
  };

  patches =
    lib.optionals (lib.versionOlder version "22") [
      # fix protobuf-targets.cmake installation paths, and allow for CMAKE_INSTALL_LIBDIR to be absolute
      # https://github.com/protocolbuffers/protobuf/pull/10090
      (fetchpatch {
        url = "https://github.com/protocolbuffers/protobuf/commit/a7324f88e92bc16b57f3683403b6c993bf68070b.patch";
        hash = "sha256-SmwaUjOjjZulg/wgNmR/F5b8rhYA2wkKAjHIOxjcQdQ=";
      })
    ]
    ++ lib.optionals ((lib.versionAtLeast version "25") && (lib.versionOlder version "33")) [
      # remove a test using the HasBits<> empty initializer list ctor, which
      # dereferences a null pointer (UB); rejected in constant evaluation by
      # clang 22+ (CWG 2823), fixed upstream in 33.0
      # https://github.com/protocolbuffers/protobuf/commit/5acc4899205ca70eea650c9b40f0bbbeaa901596
      (fetchpatch {
        url = "https://github.com/protocolbuffers/protobuf/commit/5acc4899205ca70eea650c9b40f0bbbeaa901596.patch";
        hash = "sha256-K7EjEVaVFIR7TQjaFoeNmdo6qn8RB4GF8aupdxrunp0=";
      })
    ]
    ++ lib.optionals ((lib.versionAtLeast version "32") && (lib.versionOlder version "36")) [
      # hash maps with absl::HashOf and a rotated salt instead of CRC32, whose
      # iteration order is not random enough and makes MapImplTest.RandomOrdering
      # fail (flaky) on platforms with CRC32 intrinsics, e.g. aarch64-darwin;
      # fixed upstream in 37.0.  The now-unused Crc32/HasCrc32 helpers in port.h
      # are left in place to keep the patch applicable to 32.x-35.x.
      # https://github.com/protocolbuffers/protobuf/pull/28693
      ./map-hashing-no-crc32.patch
    ]
    ++ lib.optionals ((lib.versionAtLeast version "36") && (lib.versionOlder version "37")) [
      # same as above, adjusted context for 36.x
      # https://github.com/protocolbuffers/protobuf/pull/28693
      ./map-hashing-no-crc32-36.patch
    ]
    ++ lib.optionals (lib.versions.major version == "29") [
      # fix temporary directory handling to avoid test failures on darwin
      # https://github.com/NixOS/nixpkgs/issues/464439
      (fetchpatch {
        url = "https://github.com/protocolbuffers/protobuf/commit/0e9d0f6e77280b7a597ebe8361156d6bb1971dca.patch";
        hash = "sha256-rIP+Ft/SWVwh9Oy8y8GSUBgP6CtLCLvGmr6nOqmyHhY=";
      })
    ]
    ++ lib.optionals ((lib.versionAtLeast version "30") && (lib.versionOlder version "35")) [
      # workaround nvcc bug in message_lite.h
      # https://github.com/protocolbuffers/protobuf/issues/21542
      # Caused by: https://github.com/protocolbuffers/protobuf/commit/8f7aab29b21afb89ea0d6e2efeafd17ca71486a9
      #
      # A specific consequence of this bug is a test failure when building onnxruntime with cudaSupport
      # See https://github.com/NixOS/nixpkgs/pull/450587#discussion_r2698215974
      (fetchpatch {
        url = "https://github.com/protocolbuffers/protobuf/commit/211f52431b9ec30d4d4a1c76aafd64bd78d93c43.patch";
        hash = "sha256-2/vc4anc+kH7otfLHfBtW8dRowPyObiXZn0+HtQktak=";
      })
    ]
    ++ lib.optionals ((lib.versionAtLeast version "33") && (lib.versionOlder version "35")) [
      # Fix protoc plugins crashing on big-endian platforms
      # https://github.com/protocolbuffers/protobuf/pull/25363
      (fetchpatch {
        url = "https://github.com/protocolbuffers/protobuf/commit/8282f0f8ecf8b847e5964a308e041ba3b049811c.patch";
        hash = "sha256-4c/yLuAd29Cxrz6I9F2Lj02lW2bazIcGb+86uxZY7qA=";
      })
    ]
    ++ lib.optionals ((lib.versionAtLeast version "33") && (lib.versionOlder version "36")) [
      # Fix packed enum decoding on big-endian platforms
      # https://github.com/protocolbuffers/protobuf/pull/25683
      ./fix-upb-packed-enum-be.patch
    ]
    ++ lib.optionals ((lib.versionAtLeast version "34") && (lib.versionOlder version "36")) [
      # upb linker-array fix for newer toolchains (notably GCC 15):
      # `UPB_linkarr_internal_empty_upb_AllExts` can conflict with extension
      # entries in `linkarr_upb_AllExts` during test builds.
      # Context: https://github.com/protocolbuffers/protobuf/issues/21021
      ./fix-upb-linkarr-sentinel-init.patch
    ]
    ++ lib.optionals (lib.versionAtLeast version "34") [
      # Fix BoolKeys test on big-endian
      # https://github.com/protocolbuffers/protobuf/pull/25862
      ./fix-BoolKeys-test-on-be.patch
    ];

  postPatch =
    lib.optionalString (stdenv.hostPlatform.isDarwin && lib.versionOlder version "29") ''
      substituteInPlace src/google/protobuf/testing/googletest.cc \
        --replace-fail 'tmpnam(b)' '"'$TMPDIR'/foo"'
    ''
    # Adapt https://github.com/protocolbuffers/protobuf/pull/22412 for various
    # older versions. sed -z spans newlines, so this can capture and replace
    # the full multiline #if macro.
    + lib.optionalString (lib.versionOlder version "32") ''
      sed -zi 's/\(#if \w*(clang::musttail)\)[^\n]*\(\\\n[^\n]*\)*/'\
      '\1 \&\& (defined(__aarch64__) || defined(__x86_64__) || defined(_M_X64))/' \
        src/google/protobuf/port_def.inc
    ''
    # Keep the sentinel macro non-retained for GCC 15+ to match generated
    # extension objects in linker arrays and avoid section type conflicts.
    + lib.optionalString ((lib.versionAtLeast version "34") && (lib.versionOlder version "36")) ''
      substituteInPlace upb/port/def.inc \
        --replace-fail \
          '#define UPB_LINKARR_SENTINEL UPB_RETAIN __attribute__((weak, used))' \
          '#define UPB_LINKARR_SENTINEL            __attribute__((weak, used))'
    ''
    # Fix gcc15 build failures due to missing <cstring>
    + lib.optionalString ((lib.versions.major version) == "25") ''
      sed -i '1i #include <cstring>' third_party/utf8_range/utf8_validity.cc
    '';

  preHook = ''
    export build_protobuf=${
      if (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) then
        buildPackages."protobuf_${lib.versions.major version}"
      else
        (placeholder "out")
    };
  '';

  # hook to provide the path to protoc executable, used at build time
  setupHook = ./setup-hook.sh;

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = [
    gtest
    zlib
  ];

  propagatedBuildInputs = [
    abseil-cpp
  ];

  strictDeps = true;

  separateDebugInfo = true;

  cmakeDir = if lib.versionOlder version "22" then "../cmake" else null;
  cmakeFlags = [
    (lib.cmakeBool "protobuf_USE_EXTERNAL_GTEST" true)
    (lib.cmakeFeature "protobuf_ABSL_PROVIDER" "package")
    (lib.cmakeBool "protobuf_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
  ]
  ++ lib.optionals enableShared [
    (lib.cmakeBool "protobuf_BUILD_SHARED_LIBS" true)
  ];

  doCheck =
    # Tests fail to build on 32-bit platforms; fixed in 22.x
    # https://github.com/protocolbuffers/protobuf/issues/10418
    # Also AnyTest.TestPackFromSerializationExceedsSizeLimit fails on 32-bit platforms
    # https://github.com/protocolbuffers/protobuf/issues/8460
    !stdenv.hostPlatform.is32bit;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  env = lib.optionalAttrs (lib.versions.major version == "29") {
    GTEST_DEATH_TEST_STYLE = "threadsafe";
  };

  # protoc expects to find `.proto` files relative to itself, so we put those to a separate output and add symlinks.
  postFixup = ''
    pushd "$dev" > /dev/null

    find include -name '*.proto' -print0 | while IFS= read -r -d ''' FILE; do
      mkdir -p "$proto/$(dirname "$FILE")"
      mkdir -p "$out/$(dirname "$FILE")"

      mv "$FILE" "$proto/$FILE"

      ln -s "$proto/$FILE" "$out/$FILE"
      ln -s "$proto/$FILE" "$dev/$FILE"
    done

    popd > /dev/null
  '';

  passthru = {
    tests = {
      pythonProtobuf = python3.pkgs.protobuf;
      inherit grpc;
      inherit (python3.pkgs) celery;

      version = testers.testVersion { package = protobuf; };

      pkg-config = testers.hasPkgConfigModules {
        package = protobuf;
      };
    };

    inherit abseil-cpp;

    full = symlinkJoin {
      inherit (finalAttrs.finalPackage) name;
      paths = finalAttrs.finalPackage.all;
    };
  };

  meta = {
    description = "Google's data interchange format";
    longDescription = ''
      Protocol Buffers are a way of encoding structured data in an efficient
      yet extensible format. Google uses Protocol Buffers for almost all of
      its internal RPC protocols and file formats.
    '';
    license = lib.licenses.bsd3;
    platforms = lib.platforms.all;
    homepage = "https://protobuf.dev/";
    maintainers = with lib.maintainers; [ GaetanLepage ];
    mainProgram = "protoc";
    pkgConfigModules = [
      "protobuf"
      "protobuf-lite"
    ]
    ++ lib.optionals (lib.versionAtLeast version "22") [
      "utf8_range"
    ]
    ++ lib.optionals (lib.versionAtLeast version "27") [
      "upb"
    ];
  };
})
