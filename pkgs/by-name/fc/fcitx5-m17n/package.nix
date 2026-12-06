{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  kdePackages,
  pkg-config,
  fcitx5,
  m17n_lib,
  m17n_db,
  gettext,
  nixosTests,
}:

stdenv.mkDerivation rec {
  pname = "fcitx5-m17n";
  version = "5.1.6";

  src = fetchFromGitHub {
    owner = "fcitx";
    repo = pname;
    rev = version;
    hash = "sha256-+sQu/P28XV2nkS7rxy+pTXijY1mLvmwbePaJLUtLaBg=";
  };

  nativeBuildInputs = [
    cmake
    kdePackages.extra-cmake-modules
    pkg-config
    gettext
  ];

  buildInputs = [
    fcitx5
    m17n_db
    m17n_lib
  ];

  passthru.tests = {
    inherit (nixosTests) fcitx5;
  };

  meta = {
    description = "m17n support for Fcitx5";
    homepage = "https://github.com/fcitx/fcitx5-m17n";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [
      Holiu618
    ];
    platforms = lib.platforms.linux;
  };
}
