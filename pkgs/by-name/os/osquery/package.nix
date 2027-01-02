{
  lib,
  cacert,
  cmake,
  fetchFromGitHub,
  fetchpatch,
  fetchurl,
  git,
  perl,
  python3,
  libcxxStdenv,
  ninja,
  nix-prefetch-git,
  nixosTests,
  writers,
}:

let

  info = builtins.fromJSON (builtins.readFile ./info.json);

  opensslSrc = fetchurl info.openssl;

in

libcxxStdenv.mkDerivation rec {

  pname = "osquery";

  version = info.osquery.rev;

  src = fetchFromGitHub info.osquery;

  patches = [
    ./Remove-git-reset.patch
    # Fixes for the bundled libraries without a merged upstream patch that applies:
    # - libaudit: https://github.com/linux-audit/audit-userspace/commit/6b99375dc1a4fd0f337a82ec1707e75fcf369824
    #   does not apply to the bundled version
    # - sleuthkit: missing include, and link order issue from https://github.com/osquery/osquery/pull/9424 (not merged)
    # - RocksDB: missing includes
    ./fix-bundled-libraries.patch
    # <sys/sysctl.h> has been removed from glibc 2.32
    # https://github.com/osquery/osquery/pull/9423
    (fetchpatch {
      url = "https://github.com/osquery/osquery/commit/51fb9d5e2b3c977c59a5bd2fee4968390b80d027.patch";
      includes = [
        "osquery/tables/system/linux/*"
        "osquery/tables/system/posix/*"
      ];
      hash = "sha256-znSgS1PNwbWi7dwszcgu6BJ4peRiJJ5xnhjqAnojTAs=";
    })
    # std::aligned_storage is used without including <type_traits> in the bundled aws-crt-cpp
    (fetchpatch {
      url = "https://github.com/awslabs/aws-crt-cpp/commit/f9ad934c7e3863f49245cd326e9f7f60ab306be2.patch";
      stripLen = 1;
      extraPrefix = "libraries/cmake/source/aws-sdk-cpp/src/aws-crt-cpp/";
      hash = "sha256-cGMOwfXEekexUxOeeKahuwg+L07tSnp5kZ4Up/igMk4=";
    })
    # Ill-formed constant expression in the bundled Boost, rejected since Clang 16
    (fetchpatch {
      url = "https://github.com/boostorg/numeric_conversion/commit/50a1eae942effb0a9b90724323ef8f2a67e7984a.patch";
      relative = "include";
      extraPrefix = "libraries/cmake/source/boost/src/libs/numeric/conversion/include/";
      hash = "sha256-TuJS8y/Zapno16K8KLA1775gIsy+Kl+t9u7cb+TdC98=";
    })
  ];

  nativeBuildInputs = [
    cmake
    git
    perl
    python3
    ninja
  ];

  postPatch = ''
    substituteInPlace cmake/install_directives.cmake --replace "/control" "control"
    substituteInPlace osquery/utils/config/default_paths.h \
      --replace-fail '"/opt/osquery/share/osquery/certs/"' "\"$out/share/osquery/certs/\""
    # - OpenSSL embeds the value of CC, do not give it the full path of the compiler
    # - libunwind is only provided by the upstream toolchain
    substituteInPlace libraries/cmake/formula/openssl/CMakeLists.txt \
      --replace-fail '"CC=''${CMAKE_C_COMPILER}"' "\"CC=$CC\"" \
      --replace-fail '-lunwind' ""
  '';

  cmakeFlags = [
    (lib.cmakeFeature "OSQUERY_VERSION" version)
    (lib.cmakeFeature "OSQUERY_OPENSSL_ARCHIVE_PATH" "${opensslSrc}")
    # ebpfpub and the linuxevents experiment do not support recent LLVM versions
    # https://github.com/osquery/osquery/issues/8691
    (lib.cmakeBool "OSQUERY_BUILD_BPF" false)
    (lib.cmakeBool "OSQUERY_BUILD_EXPERIMENTS" false)
  ];

  disallowedReferences = [ libcxxStdenv.cc ];

  postInstall = ''
    rm -rf $out/control
    ln -sf ${cacert}/etc/ssl/certs/ca-bundle.crt $out/share/osquery/certs/certs.pem
  '';

  passthru = {
    inherit opensslSrc;
    tests = {
      inherit (nixosTests) osquery;
    };
    updateScript = writers.writePython3 "osquery-update" {
      makeWrapperArgs = "--prefix PATH : ${lib.makeBinPath [ nix-prefetch-git ]}";
    } (builtins.readFile ./update.py);
  };

  meta = {
    description = "SQL powered operating system instrumentation, monitoring, and analytics";
    homepage = "https://osquery.io";
    license = with lib.licenses; [
      gpl2Only
      asl20
    ];
    platforms = lib.platforms.linux;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    maintainers = with lib.maintainers; [
      znewman01
      lewo
      lesuisse
    ];
  };
}
