{
  lib,
  stdenv,
  fetchFromGitHub,
  libx11,
  libxscrnsaver,
  libxext,
  glib,
  dbus,
  pkg-config,
  systemdLibs,
}:

stdenv.mkDerivation {
  pname = "lightum";
  version = "2.3.1-unstable-2014-06-07";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "poliva";
    repo = "lightum";
    rev = "123e6babe0669b23d4c1dfa5511088608ff2baa8";
    hash = "sha256-dzWUVY2srgk6BM6jZ7FF+snxnPopz3fx9nq+mVkmogc=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    dbus
    glib
    libx11
    libxscrnsaver
    libxext
    systemdLibs
  ];

  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail "libsystemd-login" "libsystemd"
  '';

  makeFlags = [
    "prefix=${placeholder "out"}"
    "bindir=${placeholder "out"}/bin"
    "docdir=${placeholder "out"}/share/doc"
    "mandir=${placeholder "out"}/share/man"
    "INSTALL=install -c"
    "INSTALLDATA=install -c -m 644"
  ];

  meta = {
    description = "MacBook automatic light sensor daemon";
    mainProgram = "lightum";
    homepage = "https://github.com/poliva/lightum";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ puffnfresh ];
    platforms = lib.platforms.linux;
  };
}
