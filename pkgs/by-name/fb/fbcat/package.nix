{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  netpbm,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fbcat";
  version = "0.5.2";

  src = fetchFromGitHub {
    owner = "jwilk";
    repo = "fbcat";
    rev = finalAttrs.version;
    sha256 = "sha256-ORzcd8XGy2BfwuPK5UX+K5Z+FYkb+tdg/gHl3zHjvbk=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  # Shebang of bin/fbgrab
  buildInputs = [ bashNonInteractive ];

  postPatch = ''
    substituteInPlace fbgrab \
      --replace 'pnmtopng' '${netpbm}/bin/pnmtopng' \
      --replace 'fbcat' "$out/bin/fbcat"
  '';

  installFlags = [
    "PREFIX=${placeholder "out"}"
  ];

  meta = {
    homepage = "http://jwilk.net/software/fbcat";
    description = "Framebuffer screenshot tool";
    license = lib.licenses.gpl2Plus;
    maintainers = [ lib.maintainers.matthiasbeyer ];
    platforms = lib.platforms.linux;
  };
})
