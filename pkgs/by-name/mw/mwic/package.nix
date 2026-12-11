{
  lib,
  stdenv,
  fetchurl,
  python3Packages,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.7.10";
  pname = "mwic";

  src = fetchurl {
    url = "https://github.com/jwilk/mwic/releases/download/${finalAttrs.version}/mwic-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-dmIHPehkxpSb78ymVpcPCu4L41coskrHQOg067dprOo=";
  };

  makeFlags = [ "PREFIX=\${out}" ];

<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [
=======
<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    python3Packages.python # Used by make install
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  nativeBuildInputs = [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    python3Packages.wrapPython
  ];

  propagatedBuildInputs = with python3Packages; [
    pyenchant
    regex
  ];

  postFixup = ''
    wrapPythonPrograms
  '';

  meta = {
    homepage = "http://jwilk.net/software/mwic";
    description = "Spell-checker that groups possible misspellings and shows them in their contexts";
    mainProgram = "mwic";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ matthiasbeyer ];
  };
})
