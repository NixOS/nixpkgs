{
  lib,
  stdenv,
  fetchFromGitLab,
  autoreconfHook,
  bison,
  flex,
  pkg-config,
  bzip2,
  check,
  ncurses,
  udevCheckHook,
  util-linux,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gfs2-utils";
  version = "3.6.1";

  src = fetchFromGitLab {
    owner = "linux-gfs2";
    repo = "gfs2-utils";
    tag = finalAttrs.version;
    hash = "sha256-sT7rds98fY2oTH6vFB8NwY8n5H022uQdyvJ6ppppdCg=";
  };

  patches = [
    ./fix-aarch64-linux-missing-u128.patch
  ];

  outputs = [
    "bin"
    "doc"
    "out"
    "man"
  ];

  nativeBuildInputs = [
    autoreconfHook
    bison
    flex
    pkg-config
    udevCheckHook
  ];
  buildInputs = [
    bzip2
    ncurses
    util-linux
    zlib
  ];

  nativeCheckInputs = [ check ];
  doCheck = true;
  doInstallCheck = true;

  enableParallelBuilding = true;

  meta = {
    homepage = "https://gitlab.com/linux-gfs2/gfs2-utils";
    description = "Tools for creating, checking and working with gfs2 filesystems";
    maintainers = with lib.maintainers; [ qyliss ];
    license = [
      lib.licenses.gpl2Plus
      lib.licenses.lgpl2Plus
    ];
    platforms = lib.platforms.linux;
  };
})
