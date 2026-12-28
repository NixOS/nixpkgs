{
  lib,
  stdenv,
  fetchgit,
  bashNonInteractive,
}:

stdenv.mkDerivation {
  pname = "opkg-utils";
  version = "unstable-2014-10-30";

  # No releases, only a git tree
  src = fetchgit {
    url = "git://git.yoctoproject.org/opkg-utils";
    rev = "762d9dadce548108d4204c2113461a7dd6f57e60";
    sha256 = "09jfkq2p5wv0ifxkw62f4m7pkvpaalh74j2skymi8lh4268krfwz";
  };

  strictDeps = true;
  __structuredAttrs = true;

  # Shebangs of the shell scripts in bin, such as opkg-build
  buildInputs = [ bashNonInteractive ];

  preBuild = ''
    makeFlagsArray+=(PREFIX="$out")
  '';

  meta = {
    description = "Helper scripts for use with the opkg package manager";
    homepage = "http://git.yoctoproject.org/cgit/cgit.cgi/opkg-utils/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.bjornfor ];
  };
}
