{
  lib,
  fetchFromGitHub,
  nix-update-script,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "antiword";
  version = "0.38.2";

  src = fetchFromGitHub {
    owner = "grobian";
    repo = "antiword";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RR8CVn+sgA4iHNVb3E4WGXfa1Z+zsfbPdYRUnrGQ9Hs=";
  };

  makeFlags = [
    "PREFIX=$(out)"
    "CC=${stdenv.cc.targetPrefix}cc"
    "LD=${stdenv.cc.targetPrefix}cc"
  ];

  installTargets = [ "global_install" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/grobian/antiword";
    description = "Convert MS Word documents to plain text or PostScript";
    license = lib.licenses.gpl2;

    platforms = with lib.platforms; linux ++ darwin;
  };
})
