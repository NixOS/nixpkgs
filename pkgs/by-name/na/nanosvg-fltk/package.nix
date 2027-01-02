{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "nanosvg-fltk";
  version = "2023-12-02";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "fltk";
    repo = "nanosvg";
    tag = "fltk_${finalAttrs.version}";
    hash = "sha256-3Nn2rrJBPSwLCX9TAFXKsctQ0AvOzOSPtJ2sa/7sdLo=";
  };

  nativeBuildInputs = [ cmake ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Simple stupid SVG parser";
    homepage = "https://github.com/fltk/nanosvg";
    license = lib.licenses.zlib;
  };
})
