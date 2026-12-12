{
  lib,
  stdenv,
  fetchFromGitLab,
  flac,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "3.0.10+git20130108.4ca41f4-1";
  pname = "shntool";

  src = fetchFromGitLab {
    domain = "salsa.debian.org";
    owner = "debian";
    repo = "shntool";
    rev = "debian/${finalAttrs.version}";
    hash = "sha256-Qn4LwVx34EhypiZDIxuveNhePigkuiICn1nBukoQf5Y=";
  };

  patches = [
    # Fix conflicts between reserved keywords `bool` (starting from C23) and custom `typedef`s.
    ./bool-type.patch
    # Fix implicit weak-typed pointer casting.
    ./function-pointer-type.patch
  ];

  prePatch = ''
    additional_patches=$(grep -v '#' ./debian/patches/series | while read patch; do echo "./debian/patches/$patch"; done | tr '\n' ' ')
    appendToVar patches $additional_patches
  '';

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    flac
  ];

  meta = {
    description = "Multi-purpose WAVE data processing and reporting utility";
    homepage = "https://packages.qa.debian.org/s/shntool.html";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ jcumming ];
  };
})
