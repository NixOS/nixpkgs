{
  lib,
  pkgs,
  clangStdenv,
  cmake,
}:

clangStdenv.mkDerivation (finalAttrs: {
  pname = "libdivide";
  version = "5.4.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = pkgs.fetchFromGitHub {
    owner = "ridiculousfish";
    repo = "libdivide";
    tag = "v${finalAttrs.version}";
    hash = "sha256-caEHdgSW3I0onp/XErXtduckpFCXwrcCvMctdtJKfh8=";
  };

  nativeBuildInputs = [ cmake ];

  meta = {
    description = "Fast integer division by constants";
    homepage = "https://github.com/ridiculousfish/libdivide";
    changelog = "https://github.com/ridiculousfish/libdivide/releases/tag/${finalAttrs.src.tag}";
    license = [
      lib.licenses.boost
      lib.licenses.zlib
    ];
    platforms = lib.platforms.linux;
    teams = [ lib.teams.rocm ];
  };
})
