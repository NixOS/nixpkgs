{
  lib,
  stdenv,
  fetchurl,
  gtk3,
  gtk3-x11,
  pkg-config,
  python3,
  gfortran,
  cfitsio,
  getopt,
  perl,
  groff,
  which,
  ncurses,
  makeWrapper,
}:

let
  python3Env = python3.withPackages (
    ps: with ps; [
      numpy
      setuptools
    ]
  );
  gtk3' = if stdenv.hostPlatform.isDarwin then gtk3-x11 else gtk3;
in

stdenv.mkDerivation (finalAttrs: {
  srcVersion = "dec26a";
  version = "20261201_a";
  pname = "gildas";

  src = fetchurl {
    # For each new release, the upstream developers of Gildas move the
    # source code of the previous release to a different directory
    urls = [
      "http://www.iram.fr/~gildas/dist/gildas-src-${finalAttrs.srcVersion}.tar.xz"
      "http://www.iram.fr/~gildas/dist/archive/gildas/gildas-src-${finalAttrs.srcVersion}.tar.xz"
    ];
    hash = "sha256-EyDUyD9kcGss/ze6Ks+La+xGD8iXXQ56gV7ga2NusXk=";
  };

  nativeBuildInputs = [
    pkg-config
    groff
    perl
    getopt
    gfortran
    which
    makeWrapper
  ];

  buildInputs = [
    gtk3'
    cfitsio
    python3Env
    ncurses
  ];

  env = {
    NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-unused-command-line-argument";

    # Workaround for https://github.com/NixOS/nixpkgs/issues/304528
    CPP = if stdenv.hostPlatform.isDarwin then "${gfortran.outPath}/bin/cpp" else "cpp";
  };

  configurePhase = ''
    runHook preConfigure

    substituteInPlace utilities/main/gag-makedepend.pl --replace '/usr/bin/perl' ${perl}/bin/perl
    source admin/gildas-env.sh -a "$CPP" -b "$CC" -c gfortran -d "$CXX" -o openmp
    echo "gag_doc:        $out/share/doc/" >> kernel/etc/gag.dico.lcl

    runHook postConfigure
  '';

  userExec = "astro class cube greg mapping sic";

  postInstall = ''
    mkdir -p $out/bin
    cp -a ../gildas-exe-${finalAttrs.srcVersion}/* $out
    mv $out/$GAG_EXEC_SYSTEM $out/libexec
    for i in ${finalAttrs.userExec} ; do
       makeWrapper $out/libexec/bin/$i $out/bin/$i \
          --set GAG_ROOT_DIR $out \
          --set GAG_PATH $out/etc \
          --set GAG_EXEC_SYSTEM libexec \
          --run 'export GAG_GAG="$HOME/.gag"' \
          --set PYTHONHOME ${python3Env} \
          --prefix PYTHONPATH : $out/libexec/python \
          --set LD_LIBRARY_PATH $out/libexec/lib/
    done
  '';

  passthru.updateScript = ./update.py;

  meta = {
    description = "Radioastronomy data analysis software";
    longDescription = ''
      GILDAS is a collection of state-of-the-art software
      oriented toward (sub-)millimeter radioastronomical
      applications (either single-dish or interferometer).
      It is daily used to reduce all data acquired with the
      IRAM 30M telescope and Plateau de Bure Interferometer
      PDBI (except VLBI observations). GILDAS is easily
      extensible. GILDAS is written in Fortran-90, with a
      few parts in C/C++ (mainly keyboard interaction,
      plotting, widgets).'';
    homepage = "https://www.iram.fr/IRAMFR/GILDAS/";
    license = lib.licenses.free;
    maintainers = [
      lib.maintainers.bzizou
      lib.maintainers.smaret
    ];
    platforms = lib.platforms.all;
  };

})
