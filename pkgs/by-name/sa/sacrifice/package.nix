{
  lib,
  stdenv,
  fetchurl,
  boost,
  hepmc2,
  lhapdf,
  pythia,
  makeWrapper,
}:

stdenv.mkDerivation {
  pname = "sacrifice";
  version = "1.0.0";

  src = fetchurl {
    url = "https://www.hepforge.org/archive/agile/Sacrifice-1.0.0.tar.gz";
    sha256 = "10bvpq63kmszy1habydwncm0j1dgvam0fkrmvkgbkvf804dcjp6g";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildInputs = [
    boost
    hepmc2
    lhapdf
    pythia
  ];
  nativeBuildInputs = [ makeWrapper ];

  patches = [
    ./compat.patch
    ./pythia83xx.patch
  ];

  preConfigure = ''
    substituteInPlace configure --replace HAVE_LCG=yes HAVE_LCG=no
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace configure --replace LIB_SUFFIX=\"so\" LIB_SUFFIX=\"dylib\"
  '';

  configureFlags = [
    "--with-HepMC=${hepmc2}"
    "--with-pythia=${pythia}"
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    "--with-LHAPDF=${lhapdf}"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "--with-LHAPDF=${lhapdf}"
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  postInstall =
    if stdenv.hostPlatform.isDarwin then
      ''
        install_name_tool -add_rpath ${pythia}/lib "$out"/bin/run-pythia
      ''
    else
      ''
        wrapProgram $out/bin/run-pythia \
          --prefix LD_LIBRARY_PATH : "${pythia}/lib"
      '';

  enableParallelBuilding = true;

  meta = {
    description = "Standalone contribution to AGILe for steering Pythia 8";
    mainProgram = "run-pythia";
    license = lib.licenses.gpl2;
    homepage = "https://agile.hepforge.org/trac/wiki/Sacrifice";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ veprbl ];
    # never built on aarch64-darwin since first introduction in nixpkgs
    broken = stdenv.hostPlatform.isDarwin;
  };
}
