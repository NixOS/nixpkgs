{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  fuse3,
  icu78,
  libuuid,
  libtool,
  libxml2,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ltfs";
  version = "2.4.9.1-10524";
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "LinearTapeFileSystem";
    repo = "ltfs";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-VMKIc7I0w7+8YyKil0RkzjXK8mzim/VDIPuBd/SQlZ8=";
  };

  patches = [
    # https://github.com/LinearTapeFileSystem/ltfs/pull/601, first commit
    ./pr-601-fix-write-NUL-terminator-for-MAM-coherency-signature.patch
    # https://github.com/LinearTapeFileSystem/ltfs/pull/657
    ./pr-657-cmake-support-building-against-libfuse3.patch
  ];

  nativeBuildInputs = [
    cmake
    icu78
    libtool
    pkg-config
  ];

  buildInputs = [
    fuse3
    icu78
    libuuid
    libxml2
  ];

  cmakeFlags = [
    "-DLTFS_WITH_FUSE2=OFF"
    "-DLTFS_ENABLE_SNMP=OFF"
  ];

  meta = {
    description = "Reference implementation of the open-source tape filesystem standard ltfs";
    homepage = "https://github.com/LinearTapeFileSystem/ltfs";
    license = lib.licenses.bsd3;
    platforms =
      lib.platforms.linux ++ lib.platforms.darwin ++ lib.platforms.freebsd ++ lib.platforms.netbsd;
    broken = stdenv.hostPlatform.isDarwin;
    maintainers = with lib.maintainers; [ implr ];
  };
})
